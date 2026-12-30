class Dogwood < Formula
  desc "Check, format, and replay Dogwood policies"
  homepage "https://github.com/dogwood-policy/dogwood"
  url "https://static.crates.io/crates/dogwood-cli/dogwood-cli-1.3.0.crate"
  sha256 "e8261922a412f0e0d8b79a8aa323bb4f1dddf4d9c2e8149dd9b63a4688d67542"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0a7cfc42d42202a18295c0c4794da8fb579803c02c3a59d038a7d143ffb9f8b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "49250fb990fb896b5b65ef7d4233ac8b83cb031487f3eeb5e5980dac8cc2a140"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e0c47a1509d2dd0dc9c1bc2ebbc3e02ed341833137c4bbda57a00ef4298418a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b2fe959942a21769fc0b5824425c46d74230b9e3c8defa7198d61b8809f2206"
    sha256 cellar: :any,                 arm64_linux:       "ae149308ab9781917ad263768f587ecdd9a68c7118a7c48c5db0e037e6b0c157"
    sha256 cellar: :any,                 x86_64_linux:      "16ad4b0fb00bd7019aa0feb435832fcb1a795ed62facc77523a5735c325d9c9e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dogwood --version")

    (testpath/"policy.dw").write "permit (principal, action, resource) when { true };"
    assert_equal <<~EOS, shell_output("#{bin}/dogwood format policy.dw")
      permit (principal, action, resource)
      when { true };
    EOS
  end
end
