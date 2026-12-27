class Neocmakelsp < Formula
  desc "Another cmake lsp"
  homepage "https://neocmakelsp.github.io/"
  url "https://github.com/neocmakelsp/neocmakelsp/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "165b1891e330ef17d6e31d1c03c445ff087ad781da49f97d2e669b220e51d760"
  license "MIT"
  head "https://github.com/neocmakelsp/neocmakelsp.git", branch: "master"

  bottle do
    manifest_sha256 "ba0a87efb1277964606b57130910a105d2a8a561dcc91f4da893a95c578a0cfa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b85655ad4c4207eeba7669dc54b675ef468009caef436029a6f587a0d980345"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14d670093b0d116c9f5974bd8d20a211a1abdfecc93133e0e2bc6e424505fd37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e42cb738d475f015fd9e1fb16694476c5fe64ae9bd3035f4acc4689220337e0a"
    sha256 cellar: :any,                 arm64_linux:       "2387d8b1cc1adb4327bce0c183f3af5e69c3902758da6c6138e791d1020643b6"
    sha256 cellar: :any,                 x86_64_linux:      "2023ac9f5d7befebbbfd7f2e335b806fef6a7c51f706da2439434ecb530d9bb3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"neocmakelsp", shell_parameter_format: :clap)
  end

  test do
    (testpath/"test.cmake").write <<~CMAKE
      cmake_minimum_required(VERSION 3.15)
      project(TestProject)
    CMAKE

    system bin/"neocmakelsp", "format", testpath/"test.cmake"
    system bin/"neocmakelsp", "tree", testpath/"test.cmake"

    version_output = shell_output("#{bin}/neocmakelsp --version")
    assert_match version.major_minor_patch.to_s, version_output
  end
end
