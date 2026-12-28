class Asio < Formula
  desc "Cross-platform C++ Library for asynchronous programming"
  homepage "https://think-async.com/Asio/"
  url "https://downloads.sourceforge.net/project/asio/asio/1.40.0%20%28Stable%29/asio-1.40.0.tar.bz2"
  sha256 "e5a837381f48370cff194b926589da81582091f22676bf6f5f7c27ffd66abdfe"
  license "BSL-1.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?Stable.*?/asio[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "86c855a07e5212e2a1a3520789d3a0388b8ab5cd3b29cfa2d9a5d1c176d17b6f"
    sha256 cellar: :any_skip_relocation, all: "ad9eb4827fa8d9cba5c8557dc549278e1971106c9a311207cda4e9a22cf2bf60"
  end

  head do
    url "https://github.com/chriskohlhoff/asio.git", branch: "master"
    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  allow_network_access! :test

  def install
    if build.head?
      cd "asio"
      system "./autogen.sh"
    end

    # NOTE: OpenSSL is only used at build time for examples and tests.
    # Dependents can still use optional SSL feature with any supported SSL
    # (e.g. OpenSSL/WolfSSL) without needing to force a dependency.
    system "./configure", "--disable-silent-rules",
                          "--without-boost",
                          *std_configure_args
    system "make", "install"
    (pkgshare/"example_http_server").install Dir["src/examples/cpp11/http/server/*.{cpp,hpp}"]
  end

  test do
    cp_r (pkgshare/"example_http_server").children, testpath
    system ENV.cxx, "-std=c++11", "-o", "http_server", *Dir["*.cpp"]

    port = free_port
    with_test_process("./http_server", "127.0.0.1", port.to_s, ".", signal: "KILL") do
      sleep 5
      assert_match "404 Not Found", shell_output("curl http://127.0.0.1:#{port}")
    end
  end
end
