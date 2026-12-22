class Dogwood < Formula
  desc "Check, format, and replay Dogwood policies"
  homepage "https://github.com/dogwood-policy/dogwood"
  url "https://static.crates.io/crates/dogwood-cli/dogwood-cli-1.2.1.crate"
  sha256 "a493b57d2c72d66ae72c84ba2bc818aa69c5032f852647046c8ca7b22a7ee6b4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "a7aadf633129a6925f37ba14075372654ae24225e34d201a6ab2ac8f7f6fb1ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "992224a71f4c19b0f813745fc04a08374c74446a988d938c080e2c1d88d2d779"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50e029a17018fa9853a74e55cb45732399ca5baf7bc23cf81003a617e3aba01f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99da2330231cc19499f4bcc5515380636353b30a8b6e8c573174a8a7e2757b38"
    sha256 cellar: :any,                 arm64_linux:       "acfe1d4c9a7f7164e297f3fa75ed08b59ba9f0f2c8ba8040ba6d8f6c681bd9e4"
    sha256 cellar: :any,                 x86_64_linux:      "c2eb417717eff1891d33bf210431bf11e1e0fda234a7b072f7dd5311c0bd89d6"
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
