class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.62.0/source-code.tar.gz"
  sha256 "4897d518844347b29e40049a8da09b11b263cdf1e79148396764c5d5e49b9aa4"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "c34f998794efaccf50452ebba235ea5b5cdd1a8bd91356525ef6f2d8f768981a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d6cd9b647a9f8453a3fe1c2b68029d6781973032dbf64d2177e6618d6c8d94bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a25703a83dbd9a0de644873d47f45fbda76fc9abab4321ee453619700decdb7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f2412dc586cc23209ecd5c7969e813e5f7520800a5286041709748531091e5d"
    sha256 cellar: :any,                 arm64_linux:       "10f9ab9afe17c71f9d735b7026ffe110bb3d822d6e5f501ad19421b240a0b4dd"
    sha256 cellar: :any,                 x86_64_linux:      "64509148599b18e5e485e17747edd3a7380c18dda597c4160e2dc18e0d9a9b8b"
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
