class Libhttpserver < Formula
  desc "C++ library of embedded Rest HTTP server"
  homepage "https://github.com/etr/libhttpserver"
  url "https://github.com/etr/libhttpserver/releases/download/2.0.2/libhttpserver-2.0.2.tar.gz"
  sha256 "6313938f21c9d7d3e3d60488a4da7f2dd524777abd8665678a8228240400df4c"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "66796991b9590263746a3317deef118707de7b13d31253f76279d4b40d795f6e"
    sha256 cellar: :any, arm64_golden_gate: "2dfd5e3b2e08fe6b99659c0505c8390a24dbb75f9d43688e1f33d86530b2d8e1"
    sha256 cellar: :any, arm64_tahoe:       "36de6ce377358ac90422c34c7801f3d23688c1bfa205c7a71a46667c7a06f499"
    sha256 cellar: :any, arm64_sequoia:     "025d3bef00e449735e15fd437e1a864c078dcb8d0d1ba8e319645f4a78c35eb4"
    sha256 cellar: :any, arm64_linux:       "145857f7adec0745cb850fa1c27bea809f4f665802edd495f53d9b0f5fc69b5c"
    sha256 cellar: :any, x86_64_linux:      "7794ee56998c86ddb52fc35f2591f46952096bae601cf2e1a122e9d53adab2f4"
  end

  head do
    url "https://github.com/etr/libhttpserver.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "gnutls"
  depends_on "libmicrohttpd"

  uses_from_macos "curl" => :test

  allow_network_access! :test

  def install
    system "./bootstrap" if build.head?
    mkdir "build" do
      system "../configure", "--disable-silent-rules", *std_configure_args
      system "make", "install"
    end
    pkgshare.install "examples"
  end

  test do
    port = free_port

    cp pkgshare/"examples/hello_world.cpp", testpath
    inreplace "hello_world.cpp", "create_webserver(8080)", "create_webserver(#{port})"

    system ENV.cxx, "hello_world.cpp",
      "-std=c++20", "-o", "hello_world", "-L#{lib}", "-lhttpserver", "-lcurl"

    with_test_process("./hello_world") do
      output = shell_output("curl --silent --show-error --retry 5 --retry-connrefused http://127.0.0.1:#{port}/hello")
      assert_match "Hello, World!", output
    end
  end
end
