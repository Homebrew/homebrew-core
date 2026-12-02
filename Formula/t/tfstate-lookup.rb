class TfstateLookup < Formula
  desc "Lookup resource attributes in tfstate"
  homepage "https://github.com/fujiwara/tfstate-lookup"
  url "https://github.com/fujiwara/tfstate-lookup/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "372d780e5110ab607e722bcfe06dfbb4a8c1708d96445b41fa2ab3b584f8fd21"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "7181c1d30f5cc4d8f207992c0ec6b1aded2dcdf16dcd33b4f846b26583036679"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3222b9083ac37f69b7509027a288fb670ce30dd3e7eb6f532e1205e23256d49c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3222b9083ac37f69b7509027a288fb670ce30dd3e7eb6f532e1205e23256d49c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3222b9083ac37f69b7509027a288fb670ce30dd3e7eb6f532e1205e23256d49c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5a29c4458e70baa511637b58c8bc8e7bef4d366315c0eec1d2eddf80233527f"
    sha256 cellar: :any,                 x86_64_linux:      "1bae57767fea1d0b9425d5d14c2bb1fdcd6d351611ee7cff69da0346e5802312"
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
