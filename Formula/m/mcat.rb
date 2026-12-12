class Mcat < Formula
  desc "Terminal image, video, directory, and Markdown viewer"
  homepage "https://github.com/Skardyy/mcat"
  url "https://github.com/Skardyy/mcat/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "8a891bf49cbbfb5b1476d633841bbe2821936d8165591bd7d2d612b5122e90ae"
  license "MIT"
  head "https://github.com/Skardyy/mcat.git", branch: "main"

  bottle do
    manifest_sha256 "1f3446a0282965ea74005b968bd83d7487a4fea35b113e5564c03cc0ecc2c8b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be628a47faf9840647e6d14227077e8721779d393c6113b23651ce53b4a52a38"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e37c24d21d1dbc89e0528239fe545098c7ad6ecc101eafc8ff3d239c43c7062e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c08537bf20e5366c24dcc01e52d128af00ed8901f4ee9aee9d0b1622e32608c3"
    sha256 cellar: :any,                 arm64_linux:       "6218bb8ee5f78ff1cf51cf8d9eb34a48891197ab877bf33e12121567f24f985c"
    sha256 cellar: :any,                 x86_64_linux:      "3d069d38e60848d55b8712a200100a1fcda07793f1e84934ca3dca4e481b1adb"
  end

  depends_on "rust" => :build

  conflicts_with "mtools", because: "both install `mcat` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/core")

    generate_completions_from_executable(bin/"mcat", "--generate", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcat --version")

    (testpath/"test.md").write <<~MD
      # Hello World

      This is a **test** of _mcat_!
    MD

    output = shell_output("#{bin}/mcat #{testpath}/test.md")
    assert_match "# Hello World\n\nThis is a **test** of _mcat_!", output
  end
end
