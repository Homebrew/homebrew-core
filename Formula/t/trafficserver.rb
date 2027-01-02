class Trafficserver < Formula
  desc "HTTP/1.1 and HTTP/2 compliant caching proxy server"
  homepage "https://trafficserver.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=trafficserver/trafficserver-10.2.2.tar.bz2"
  mirror "https://archive.apache.org/dist/trafficserver/trafficserver-10.2.2.tar.bz2"
  sha256 "f4be2b5cd49d50414d520e64b4aa6695a1d5be3ab9f1c115d1bc88c78afabe9d"
  license "Apache-2.0"
  revision 1
  head "https://github.com/apache/trafficserver.git", branch: "master"

  bottle do
    manifest_sha256 "3005406720f8f795b711ec15d3d45b67815bca83052427a58002034413081273"
    sha256 arm64_golden_gate: "0dd8d6fba304141c1e5f31a4c72759f561d4e7ee4f8a78d195337adc0320cc6a"
    sha256 arm64_tahoe:       "7178f2cdb1de3b1c281e0c05576228d6220355779af5b6682567e88908c02d77"
    sha256 arm64_sequoia:     "8e15ceb0259463848276d833a8948e08e1022b999ff3b0ebd2432705d9f8e599"
    sha256 arm64_linux:       "65df406ae310331b58e139b5464b19d16cc237071c0cbe54affeb30d6e710c99"
    sha256 x86_64_linux:      "084936905a1869bb3d6274ef3f37429aeeeec933efb433d0ce5ca2dfd57be18e"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "brotli"
  depends_on "hwloc"
  depends_on "imagemagick"
  depends_on "libmaxminddb"
  depends_on "luajit"
  depends_on "nuraft"
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "xz"
  depends_on "yaml-cpp"
  depends_on "zstd"

  uses_from_macos "flex" => :build
  uses_from_macos "ncurses"

  on_linux do
    depends_on "libcap"
    depends_on "libunwind"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_EXPERIMENTAL_PLUGINS=ON",
                    "-DCMAKE_INSTALL_LOCALSTATEDIR=#{var}",
                    "-DCMAKE_INSTALL_RUNSTATEDIR=#{var}/run/trafficserver",
                    "-DEXTERNAL_YAML_CPP=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # CMAKE_INSTALL_SYSCONFDIR doesn't work as install_configs.cmake prepends the prefix
    configs = (prefix/"etc/trafficserver").children.select(&:file?)
    pkgetc.install configs
    (prefix/"etc/trafficserver").install_symlink configs.map { |config| pkgetc/config.basename }

    (var/"log/trafficserver").mkpath
    (var/"run/trafficserver").mkpath
    (var/"trafficserver").mkpath
  end

  test do
    if OS.mac?
      output = shell_output("#{bin}/trafficserver status")
      assert_match "Apache Traffic Server is not running", output
    else
      output = shell_output("#{bin}/trafficserver status 2>&1", 3)
      assert_match "traffic_server is not running", output
    end
  end
end
