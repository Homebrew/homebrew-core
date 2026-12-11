class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.65.1/source-code.tar.gz"
  sha256 "938236d6e5b3af849d0822c08464c9c18ff7eeffc697c170d4bacbffe55b492d"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "46aedfb0b6345f0f5bab93068fce23287fca1575a68392e6315b09c5662b067a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4d65b614a18f9ac90af389feddf5bf18b0063d9e2b4cefe1378d79723d0c3da"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7f1669197b3228bb71b37f42c1dee80d52e5dd2c679737eab61291c9eea9379"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f98c303438518673a7fb291cf9dff74e5d254334907424eefca31a025c6569bb"
    sha256 cellar: :any,                 arm64_linux:       "b6e652bf8dac713d8166377b461adc23eafc4bc203a2a96ccea0c30850157759"
    sha256 cellar: :any,                 x86_64_linux:      "016d11acb4e2b24cc05e370787bb97155e2954695e59c98be4861460105d8778"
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
