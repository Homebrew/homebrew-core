class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.64.0/source-code.tar.gz"
  sha256 "786e207e81715a222fb530a8bcd91f7540386c6d43e1cfd2c26f9fc86782816b"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "f5e6dc23ea41131f94c6251e26742036f49b95af07eb0dd85e5824ca62a60f86"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f3cec83d05a2d9754b51f10e3f654dfaca0f9568a4c1abb18dd5a451267b634"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "274f4a21ecf55b0066bba1aa6b0d766bb34f408311b7441bc176037128989f3c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34e961d6761373f141b4f12f311ebfb0db1ecea11d9d77dc632199f29a0e393b"
    sha256 cellar: :any,                 arm64_linux:       "5d0ee82dae66830a383289d9197a145a0ac12a669335813600eef9963a9011ff"
    sha256 cellar: :any,                 x86_64_linux:      "db7ab71dc2dc155e20cdc5778678f265990312bac459332d8efa6dcab8e6ca96"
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
