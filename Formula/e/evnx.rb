class Evnx < Formula
  desc "Comprehensive CLI tool for managing .env files"
  homepage "https://evnx.dev"
  url "https://github.com/urwithajit9/evnx/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "65acf5c627002c4fcbd3cfb5621a55ca559a528442ff18ab9e837882c40b9356"
  license "MIT"

  bottle do
    manifest_sha256 "edacd8bd9584cf7edb64a5073264fc9e7c391a2af9249651e15bdb7230b60c9f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ef8fe354585ab9752b44c36c482083371fdd369414bf565b7aee73c3972bcd1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a3adc20573a09e9a2c276afbae6bedf8d514fbcd946ae0ec0334c9a2a0b6303"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a43dfe5128526e6d3e323daedb22bd5e5ac9d0c9fc3691fc36fe390a2699ef08"
    sha256 cellar: :any,                 arm64_linux:       "6f76c0a7a9f6869ff2277631084938fdfc61b62a86ad9a4079e16e5e3bbfaef1"
    sha256 cellar: :any,                 x86_64_linux:      "c7e83ab343abb6b2ba84138f95843f2eab6748ee43d5763acbaac543ecb0734f"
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
    assert_match version.to_s, shell_output("#{bin}/evnx --version")

    system bin/"evnx", "init", "--yes"
    assert_path_exists testpath/".env"
    assert_match "All checks passed", shell_output("#{bin}/evnx validate")

    (testpath/".env.example").append_lines "API_KEY="
    assert_match "Validation failed", shell_output("#{bin}/evnx validate 2>&1", 1)
  end
end
