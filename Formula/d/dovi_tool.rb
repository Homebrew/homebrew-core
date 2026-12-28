class DoviTool < Formula
  desc "CLI tool for Dolby Vision metadata on video streams"
  homepage "https://github.com/quietvoid/dovi_tool/"
  url "https://github.com/quietvoid/dovi_tool/archive/refs/tags/2.3.5.tar.gz"
  sha256 "5061e55adf40437fb0ea476c525c515b944df395921efc7f167f7a17d7ac3d0e"
  license "MIT"
  compatibility_version 1
  head "https://github.com/quietvoid/dovi_tool.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dd0d58ddef080c3b34b0fda8e72b6452718f7afa4e5c6a8402aa14be8e754386"
    sha256 cellar: :any, arm64_golden_gate: "01cfc950262febc201056d6bc74b44211271f93c6822de20a7151f5b6ac0ca8a"
    sha256 cellar: :any, arm64_tahoe:       "a8f329736c4844d3a8eb5a5a6babdfb8e21b261f3b0032b557ee196ea16d6438"
    sha256 cellar: :any, arm64_sequoia:     "cce543e24b31d2a4335309835bcce58e48debaa17435bd05dc00bde3a82069ff"
    sha256 cellar: :any, arm64_linux:       "cd9e520aab0a6fa9f4ace992082f2fc90c532cdd9db98b1fa695f3a46d361fc8"
    sha256 cellar: :any, x86_64_linux:      "d61b62eaaf58547d8dec87ff85eb8cbdcaf895b30bcf1e4913e5c9a537d28fe7"
  end

  depends_on "cargo-c" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "fontconfig"
    depends_on "freetype"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    system "cargo", "metadata", "--locked", "--format-version=1"

    cd "dolby_vision" do
      system "cargo", "fetch", *std_cargo_fetch_args
      system "cargo", "metadata", "--locked", "--format-version=1"
    end
  end

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "assets"

    # Install the C library
    cd "dolby_vision" do
      system "cargo", "cinstall", "--jobs", ENV.make_jobs.to_s, "--release", "--locked",
                      "--prefix", prefix, "--libdir", lib
    end
    pkgshare.install "dolby_vision/examples"
  end

  test do
    output = shell_output("#{bin}/dovi_tool info #{pkgshare}/assets/hevc_tests/regular_rpu.bin --frame 0")
    assert_match <<~EOS, output
      Parsing RPU file...
      {
        "dovi_profile": 8,
        "header": {
          "rpu_nal_prefix": 25,
    EOS

    assert_match "dovi_tool #{version}", shell_output("#{bin}/dovi_tool --version")

    cp_r "#{pkgshare}/examples", testpath
    inreplace "examples/capi_rpu_file.c", "../../assets", "#{pkgshare}/assets"

    system ENV.cc, "-o", "test", "examples/capi_rpu_file.c", "-I#{include}", "-L#{lib}", "-ldovi"
    assert_match "Parsed RPU file: ", shell_output("./test")
  end
end
