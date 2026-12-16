# Deterministic source overlay; preserve upstream ABI and copyright notices.
require "fileutils"
module OMSourcePatch
  MARKER = "/* RUBY-OM native extension, revision 2 */"
  NATIVE = <<~'C'
    /* RUBY-OM native extension, revision 2 */
    static VALUE
    om_byte_stats(VALUE self, VALUE input)
    {
        StringValue(input);
        const unsigned char *p = (const unsigned char *)RSTRING_PTR(input);
        long len = RSTRING_LEN(input);
        unsigned long long sum = 0;
        for (long i = 0; i < len; ++i) {
            sum += p[i];
        }
        return rb_ary_new_from_args(2, LONG2NUM(len), ULL2NUM(sum));
    }

    /* Native byte histogram: no callbacks or allocation while reading the buffer. */
    static VALUE
    om_byte_histogram(VALUE self, VALUE input)
    {
        StringValue(input);
        unsigned long long counts[256] = {0};
        const unsigned char *p = (const unsigned char *)RSTRING_PTR(input);
        long len = RSTRING_LEN(input);
        for (long i = 0; i < len; ++i) {
            counts[p[i]]++;
        }
        VALUE result = rb_ary_new_capa(256);
        for (int i = 0; i < 256; ++i) {
            rb_ary_push(result, ULL2NUM(counts[i]));
        }
        return result;
    }

  C
  INIT = <<~'C'
        VALUE om = rb_define_module("RubyOM");
        rb_define_const(om, "DISTRIBUTION", rb_obj_freeze(rb_usascii_str_new_cstr("RUBY-OM ULTRA")));
        rb_define_const(om, "PATCH_REVISION", INT2FIX(2));
        rb_define_singleton_method(om, "byte_stats", om_byte_stats, 1);
        rb_define_singleton_method(om, "byte_histogram", om_byte_histogram, 1);
  C
  def self.replace_once(source, before, after)
    raise ArgumentError, "upstream anchor not unique: #{before.inspect}" unless source.scan(before).length == 1
    source.sub(before) { after }
  end
  def self.transform(source)
    raise ArgumentError, "patch already applied" if source.include?("/* RUBY-OM native extension, revision ")
    source = replace_once(source, "    \"ruby \" RUBY_VERSION RUBY_PATCHLEVEL_STR", "    \"ruby-om \" RUBY_VERSION RUBY_PATCHLEVEL_STR")
    source = replace_once(source, "void\nInit_version(void)", NATIVE + "void\nInit_version(void)")
    replace_once(source, '    rb_provide("ruby2_keywords.rb");', INIT + "\n    rb_provide(\"ruby2_keywords.rb\");")
  end
  def self.apply(path)
    original = File.binread(path)
    updated = transform(original)
    File.binwrite(path, updated)
  end
end
if $PROGRAM_NAME == __FILE__
  abort "usage: ruby runtime/patch.rb SOURCE_DIRECTORY" unless ARGV.size == 1
  OMSourcePatch.apply(File.join(ARGV.first, "version.c"))
end
