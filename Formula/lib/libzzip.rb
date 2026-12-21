class Libzzip < Formula
  desc "Library providing read access on ZIP-archives"
  homepage "https://github.com/gdraheim/zziplib"
  url "https://github.com/gdraheim/zziplib/archive/refs/tags/v0.13.81.tar.gz"
  sha256 "264f3d07d66fa32b2d18918c85de702242913970f3bdfaa349d13b0ebf9b3976"
  license any_of: ["LGPL-2.0-or-later", "MPL-1.1"]

  bottle do
    manifest_sha256 "014da6b684341f6d8ca29a66c068a027abf196a77c579cb7f669f9369235c55c"
    sha256 cellar: :any, arm64_golden_gate: "737c960136f30c83e10835df16503ee9b632d325d4b698a4851e3ae7ca520bf9"
    sha256 cellar: :any, arm64_tahoe:       "09b4dd5be95240c51cc91675ed49ddf4b1eb31da95b6f6c13a4a38670ceb8610"
    sha256 cellar: :any, arm64_sequoia:     "a5af084ef2118bb13ff008095ee1a6af9987cabd995effcd0f537e7361b9a972"
    sha256 cellar: :any, arm64_linux:       "ec38dad8ae0a0c2aa2724cd02ac4535e15494569f90c36782a645cb7c7c6d686"
    sha256 cellar: :any, x86_64_linux:      "862db003fb7ed2c72cccef0e6810de7271d82e64bfbfb022bc747174f12cb243"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  uses_from_macos "python" => :build
  uses_from_macos "zip" => :test

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Fix missing PATH_MAX declaration on Linux
  patch do
    url "https://github.com/gdraheim/zziplib/commit/db75ed8a61e60625226ca7cb52a851f8e5cd2fd8.patch?full_index=1"
    sha256 "634cf1614f014421c9b9eb004fdbca9cf690040147dd19834ca121937cc3861e"
    type :unofficial
    resolves "https://github.com/gdraheim/zziplib/pull/201"
  end

  deny_network_access!

  def install
    args = %W[
      -DZZIPTEST=OFF
      -DZZIPSDL=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"README.txt").write("Hello World!")
    system "zip", "test.zip", "README.txt"
    assert_equal "Hello World!", shell_output("#{bin}/zzcat test/README.txt")
  end
end
