class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.66.2/source-code.tar.gz"
  sha256 "acaf505e05e3c668e1f74b2e4b07b3555340eccd34fc666343dacee8eb34b717"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "54584a0115507e889ee60881d219551570be6c9b46c26a737489aa2501f1d5b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "87464cfcaa007f5a58b10255b2ee599ed47f57241755974600efb96ab8c31179"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d547ce444600bbbacea98954e639be34503be8450792c1bd3dd6877ef05aaa9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ac1bf6f4b56d20295a7a4fd749bf2b6e6cb72146c9a474a2c04358514550904"
    sha256 cellar: :any,                 arm64_linux:       "7cbc5c9d8b0346cf097bb358a8631f27c081d9815946d4a27d3a90ce567823a2"
    sha256 cellar: :any,                 x86_64_linux:      "ff1c37f22a4688501bff060748a2b686582c148dff5e3f23b71850596497a2ad"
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
