class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.67.0/source-code.tar.gz"
  sha256 "8a3dd6bcc29ccbc41f7eb15f3b98d58201c714124a2eabcf4d5c8c05e4583269"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "a1f5429750e8cc8f3d60ddb63fcbbf593d8ceb4dd87fb8aaaf14f947739b59eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b284f98f78fd745b20859c6dacec540fb61fb2a4711a97f6e3b6376a88f3a46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bd3ebbe027fe09343ac478450435cdc2ca02b9d4137ce72e42e2518692a7d461"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8762f25dfcc4d34902c9d8505c8866e869d5cf4161eb89369fb8ebbb324574ad"
    sha256 cellar: :any,                 arm64_linux:       "ca3692a6327b288d7393cef89496e8088ce2697e8a7efc630d5ca56eece053b2"
    sha256 cellar: :any,                 x86_64_linux:      "b91ea9e463ec4b0ea0b308700f410fe8331fb092ed488c3b1418f92d0df87347"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mago --version")

    (testpath/"example.php").write("<?php echo 'Hello, Mago!';")
    output = shell_output("#{bin}/mago lint . 2>&1")
    assert_match "Missing `declare(strict_types=1);` statement at the beginning of the file", output

    (testpath/"unformatted.php").write("<?php echo 'Unformatted';?>")
    system bin/"mago", "fmt"
    assert_match "<?php echo 'Unformatted';?>", (testpath/"unformatted.php").read
  end
end
