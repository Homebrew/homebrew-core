class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.63.0/source-code.tar.gz"
  sha256 "1126c8ac92baa550eaf32d43cc394cf4819429fa1c8f181453514e29fdd9ad34"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "a638790c57f4451f937f5caedbbbad8e8207a4f4a47d0bd73e5fab19040d0aac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b98d4d948e4398ae38aa7efebcb85f5985c7cc01b6aa69900df879daf9c30870"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c7869ed6f1055313309e68ee23d4a3beaa42d8da0374878e89bbb6a4b4899f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b36f55df0880048c7eeff62b207d02b13c18147444fd4f98fb8ab0ccbc391c1c"
    sha256 cellar: :any,                 arm64_linux:       "6e62c8c7cf745461274c4f518c1d942a10c9cc1196c9caac9cb4700a5dfc21ea"
    sha256 cellar: :any,                 x86_64_linux:      "8c62335565ef7ad01140e2105ff16af5f745eb2adb334801b5dda5b2387b35f3"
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
