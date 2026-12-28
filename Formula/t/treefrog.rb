class Treefrog < Formula
  desc "High-speed C++ MVC Framework for Web Application"
  homepage "https://www.treefrogframework.org/"
  url "https://github.com/treefrogframework/treefrog-framework/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "413271152b96b77504e75852ab0fbb487f440aa1eaca988e6d25f333f3975710"
  license "BSD-3-Clause"
  head "https://github.com/treefrogframework/treefrog-framework.git", branch: "master"

  livecheck do
    url :head
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b9c60f0d49f25d93280230cd8f54f8771e8d43ba6059f50f1af39c6388639351"
    sha256 arm64_golden_gate: "fc7f592c49f9c7315300811568b8b7f54618f1d1c25ce28b83d04a6af0750669"
    sha256 arm64_tahoe:       "fc7f592c49f9c7315300811568b8b7f54618f1d1c25ce28b83d04a6af0750669"
    sha256 arm64_sequoia:     "10d2a30ba4deeaee2392fc1110bb37109ceac8dceec89bdd0e6829e0c8356033"
    sha256 arm64_linux:       "e9c886651fe5cbde0483999e4eee83edafa2f6d81b63366a117547c750c8e624"
    sha256 x86_64_linux:      "c408ba85440e8a5d6c55dcdc1e0290feadf18cc9347a90428e7fb31f67c9a0b5"
  end

  depends_on "pkgconf" => :build
  depends_on "glog"
  depends_on "lz4"
  depends_on "mongo-c-driver"
  depends_on "qtbase"
  depends_on "qtdeclarative"
  depends_on "xxhash"

  on_linux do
    depends_on "liburing"
  end

  deny_network_access!

  def install
    rm_r("3rdparty")
    # Skip unneeded CMake check
    inreplace "configure", "if ! which cmake ", "if false "

    system "./configure", "--prefix=#{prefix}",
                          "--enable-shared-glog",
                          "--enable-shared-lz4",
                          "--enable-shared-mongoc"
    system "make", "-C", "src", "install"
    system "make", "-C", "tools", "install"
  end

  test do
    ENV.delete "CPATH"
    system bin/"tspawn", "new", "hello"
    assert_path_exists testpath/"hello"
    cd "hello" do
      assert_path_exists Pathname.pwd/"hello.pro"

      system formula_opt_bin("qtbase")/"qmake"
      assert_path_exists Pathname.pwd/"Makefile"
      system "make"
      system bin/"treefrog", "-v"
    end
  end
end
