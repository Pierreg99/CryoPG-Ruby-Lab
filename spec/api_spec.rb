require_relative "../lib/cryopg"
RSpec.describe CryoPG::API do
  it "returns a stable health contract" do
    expect(described_class.health).to include(status: "ok", version: CryoPG::VERSION)
  end
  it "rejects missing routes" do
    expect(described_class.response("/missing").first).to eq(404)
  end
end
