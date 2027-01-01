class Evnx < Formula
  desc "Comprehensive CLI tool for managing .env files"
  homepage "https://evnx.dev"
  url "https://github.com/urwithajit9/evnx/archive/refs/tags/v0.17.1.tar.gz"
  sha256 "9f01a5493649f63094ef59eb981a0a66ebb5a3d1b88f0516b2b8e3dbed19f1d8"
  license "MIT"

  bottle do
    manifest_sha256 "b2c768c09d137926d923967be479cdeca4b24db559d8e36cf596b3bb07853a91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88cb197fd54b44a9b473002085633487f89124b3ee7415f7fe13bc992f43cfc4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b0a71161a474dc0c0806e6decd02085b8a023356a50d4f2df1a07d9a6e8d8d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6bf1b0cc18ac9629fcb0d2ef9087c7603e8995eb5280229a19655a9d185a2463"
    sha256 cellar: :any,                 arm64_linux:       "01e165e3fa49d6557671837714c778ab597bb163d73f52b2aba5efc0aeeb0a9e"
    sha256 cellar: :any,                 x86_64_linux:      "01fbdb0c78534465363a8921022d1d71cbc29717b14111ff302091f1baa348ca"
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
