class Luau < Formula
  desc "Fast, safe, gradually typed embeddable scripting language derived from Lua"
  homepage "https://luau.org"
  url "https://github.com/luau-lang/luau/archive/refs/tags/0.750.tar.gz"
  sha256 "a9606cd79527923a1c9fb05678e81bee8fa4b3acc7e15085b965ebfbec2bf99c"
  license "MIT"
  version_scheme 1
  head "https://github.com/luau-lang/luau.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8cf2d844df31def03f81143a74ad171d91b1988844e075a99099b8b92a20e596"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8639cad14375db2c406a2559c7e5b2d13128120aadca78bc87d7267780b8523f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0cd6b9ed690e58a1a8efdc3f3107e7ba92762fb8fd73589e87c4394ec90cdcf7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7e19a87d2acbe5f2b0f67db3f18f6786fe4b93597299fd48b7de1f04bffe232"
    sha256 cellar: :any,                 arm64_linux:       "2abe20f8de27bc9714fe7a1ad16caef7dfedc04db6f25eac049765cb4e3f8110"
    sha256 cellar: :any,                 x86_64_linux:      "379b6aa6813799423a87e15724038a403b5a8f42711a9adcb724b07d8431a1f0"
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
