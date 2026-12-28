class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.72.2/source-code.tar.gz"
  sha256 "93af0842c25b2b81aada8eb2551f7092e7d5ca5d3e0bcec9ed520848f7a4f1f4"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "ad1d8745abb93ab8a0eaacf608f1f9f8cc3c219e82b10b6e95ae6ad83096c846"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b39ff5451f000a47f8c9e5f7c1ead7f7372161880bbcd8f5cd313ceea0daac2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d383a882f9df144d28c7bf503a3042f1b807e464253d6815ad0af94bfc0fad8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0241fed942f34d96798f66ffeaf16cc8f2cbab4aa5a9a46dea2b1039504a6ff5"
    sha256 cellar: :any,                 arm64_linux:       "9ded1d783c68bb18a047e9316eaa08e55d5bb24c91e16df67f8619cf03b60ec5"
    sha256 cellar: :any,                 x86_64_linux:      "d003a5436b0d5fd5ddee81a5f63ddcae8533f651ae74d96a0152d7784fa0da7a"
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
