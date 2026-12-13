class Dogwood < Formula
  desc "Check, format, and replay Dogwood policies"
  homepage "https://github.com/dogwood-policy/dogwood"
  url "https://static.crates.io/crates/dogwood-cli/dogwood-cli-1.2.1.crate"
  sha256 "a493b57d2c72d66ae72c84ba2bc818aa69c5032f852647046c8ca7b22a7ee6b4"
  license "Apache-2.0"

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
