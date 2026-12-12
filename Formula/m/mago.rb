class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.66.0/source-code.tar.gz"
  sha256 "224cb6275b1d8f6cc88e335ace2bdc1e4c8f348e5a913aafb52fcee2ed7eb852"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "f9da9e4440fed7295959e3d15e6ccf495b15bfc1855144e70d796d4007b63195"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f0f2c9193d23a92901eb54d8a6647b4b712942feb7c4a8f92c908c94cdaf384"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "403a9a064ebf60db7f65d558278b94f1193975a785e019b2f7177af12df6c274"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b335a0045bbdbaa0bbb4e22dc09fc4d8bff937819a45927f7c7cc76706c9d35a"
    sha256 cellar: :any,                 arm64_linux:       "bf6859eacfbb733e815389c906e7d0fe314dae0e48aac6a32c24f923df81d96e"
    sha256 cellar: :any,                 x86_64_linux:      "37899b1e5df2b0d9645c491f85fee1a624e7aa8f94785d8d44d0fc4bf807242f"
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
