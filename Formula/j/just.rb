class Just < Formula
  desc "Handy way to save and run project-specific commands"
  homepage "https://just.systems"
  url "https://github.com/casey/just/archive/refs/tags/1.60.0.tar.gz"
  sha256 "cafc7ad44e53829ff49b1c678a7c203490e209b54ba2285a76a76ae28531ef59"
  license "CC0-1.0"
  compatibility_version 1
  head "https://github.com/casey/just.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "232e4cb5ea3206a286a1b6eb08e6f66c365e3d20a7b67a62dd07f2b6501b80bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56f03c16a3a48df631604b5023b8f4ffbcc24afc18ca06a37df699cd4a772c90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "07cb260f6bae9c868f345c6ec5a1426f0d2ab3bad6fcd6de23e93bda97f86951"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7867dc5ca76d1ab4e505bf6b2db7f693546802d9b11749289b445627b8a7bf02"
    sha256 cellar: :any,                 arm64_linux:       "d9c377fa6d46669f77a004f3f917503ef8a088874efca66e9e99edbb51c8c93e"
    sha256 cellar: :any,                 x86_64_linux:      "c157d143751d8039acee140adeec54363c20a2a4c67d8d3970b5f531b344091b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"just", shell_parameter_format: "--completions=")
    (man1/"just.1").write Utils.safe_popen_read(bin/"just", "--man")
  end

  test do
    (testpath/"justfile").write <<~MAKE
      default:
        touch it-worked
    MAKE
    system bin/"just"
    assert_path_exists testpath/"it-worked"

    assert_match version.to_s, shell_output("#{bin}/just --version")
  end
end
