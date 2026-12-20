class TfstateLookup < Formula
  desc "Lookup resource attributes in tfstate"
  homepage "https://github.com/fujiwara/tfstate-lookup"
  url "https://github.com/fujiwara/tfstate-lookup/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "dad1c9237f4d583348934176a97f356013cb76d3fc9b990f50961d422c8c91bd"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "8470e712667a5cfe0a3f83ea87c4eb798c3eb37c98a1acac4ef4053815c78a3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40fbd351b4a29a98371d4457a41161d959f61ed940db357c66a80cdc34a81850"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40fbd351b4a29a98371d4457a41161d959f61ed940db357c66a80cdc34a81850"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40fbd351b4a29a98371d4457a41161d959f61ed940db357c66a80cdc34a81850"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dcd5e6c54775c0b9c70a89c6e4761bbb60b3c93d7b7bbfa768b4dedc53978721"
    sha256 cellar: :any,                 x86_64_linux:      "bca362f0a083e67eef8989257f6a42d1572b0b8e75d095c62bcf5bf750636380"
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
