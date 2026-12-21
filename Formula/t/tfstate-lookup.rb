class TfstateLookup < Formula
  desc "Lookup resource attributes in tfstate"
  homepage "https://github.com/fujiwara/tfstate-lookup"
  url "https://github.com/fujiwara/tfstate-lookup/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "ea5f166dd68309400f08548d2ffe01691da8757bcaf8730f6884785cf612a004"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "4ebeec9d3c17a98e8f09e8dbe7a27a55d31d6bf2f31f0345ffd328378efe45e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d83c914e14f02820021a3f6f8119c3244bf57f5220c5c39a3bacdf16d2d2eca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d83c914e14f02820021a3f6f8119c3244bf57f5220c5c39a3bacdf16d2d2eca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6d83c914e14f02820021a3f6f8119c3244bf57f5220c5c39a3bacdf16d2d2eca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f64cdcd629b2b8ae81db2f932c6d2a4b984f041bbb894f2a997e35a5aed51904"
    sha256 cellar: :any,                 x86_64_linux:      "647a4fa848f0041a0dc480b3a04105c1a0d8a834b933fe2cee0f005cc13d2709"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/tfstate-lookup"
  end

  test do
    (testpath/"terraform.tfstate").write <<~JSON
      {
        "version": 4,
        "terraform_version": "1.7.2",
        "resources": []
      }
    JSON

    output = shell_output("#{bin}/tfstate-lookup -dump")
    assert_match "{}", output
  end
end
