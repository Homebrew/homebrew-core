class Luau < Formula
  desc "Fast, safe, gradually typed embeddable scripting language derived from Lua"
  homepage "https://luau.org"
  url "https://github.com/luau-lang/luau/archive/refs/tags/0.751.tar.gz"
  sha256 "d3646b335c301c2a178ebf4569d4e850941a98ae0a48c53e23d60ce002302112"
  license "MIT"
  version_scheme 1
  head "https://github.com/luau-lang/luau.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "49e705bc3fee0aa587446a53b9fd640ddd85be385d9db48fc8de7e814fb64231"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff415ad7fc5e3364d0624c14e4a79b6f46dafdfb20087380b4a7345cee64cea6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "606853b56e6f16a5f7a2cb09b265b5893eef0686aceab09d8262db35f3322696"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3dfebe619467d2cc43ca2564ec6d3b589cd17c05eff37ad237e28df328fea4fe"
    sha256 cellar: :any,                 arm64_linux:       "918d4676f48c7567b4f54016fe066f8a6fab1c1a5b927ca97533b96ecf7ca748"
    sha256 cellar: :any,                 x86_64_linux:      "da40fc34529fdc90b128601b9dbe230f0de540e7753591346ce8b76cefb807e7"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DLUAU_BUILD_TESTS=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    bin.install %w[
      build/luau
      build/luau-analyze
      build/luau-ast
      build/luau-compile
      build/luau-reduce
    ]
  end

  test do
    (testpath/"test.lua").write "print ('Homebrew is awesome!')\n"
    assert_match "Homebrew is awesome!", shell_output("#{bin}/luau test.lua")
  end
end
