class Et < Formula
  desc "Remote terminal with IP roaming"
  homepage "https://mistertea.github.io/EternalTerminal/"
  url "https://github.com/MisterTea/EternalTerminal/archive/refs/tags/et-v7.1.1.tar.gz"
  sha256 "7f5ab26f5cc18e66184d806648a2437c447b549ca106a7e6107f793435e39270"
  license "Apache-2.0"
  revision 1

  bottle do
    manifest_sha256 "bf493d0cc4c4db5adadf615a7714025b87a1b605d3922186e7edfe1b87d729e5"
    sha256 cellar: :any, arm64_golden_gate: "51cc94fdfd8ce8419fb1634f69593ecc9a16ee11771b908379efe1625fc6526d"
    sha256 cellar: :any, arm64_tahoe:       "081e02a611a4357146c3069a70a5bd176772314554672620ed03a214bce3a95c"
    sha256 cellar: :any, arm64_sequoia:     "49f856634d49d2bb5e328f8adb9f6abb46f08140c16e10b385b6187702396a81"
    sha256 cellar: :any, arm64_linux:       "e8eb62d4f20aecc9e60424f7aa21fa879c4690533115d714ad357f686aca3b1a"
    sha256 cellar: :any, x86_64_linux:      "aa04a43a25f11f048ecc127fea5323a2549ff591f91ea064af62a9e6a5b32355"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "abseil"
  depends_on "libsodium"
  depends_on "openssl@4"
  depends_on "protobuf"

  on_linux do
    depends_on "brotli"
    depends_on "libunwind"
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    # https://github.com/protocolbuffers/protobuf/issues/9947
    ENV.append_to_cflags "-DNDEBUG"
    # Avoid over-linkage to `abseil`.
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    args = %W[
      -DDISABLE_VCPKG=ON
      -DDISABLE_SENTRY=ON
      -DDISABLE_TELEMETRY=ON
      -DBUILD_TESTING=OFF
      -DPYTHON_EXECUTABLE=#{which("python3")}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Remove Windows-specific script
    rm bin/"et1.cmd"

    etc.install "etc/et.cfg"
  end

  service do
    run [opt_bin/"etserver", "--cfgfile", etc/"et.cfg"]
    keep_alive false
    working_dir HOMEBREW_PREFIX
    error_log_path var/"log/et/etserver.err"
    log_path var/"log/et/etserver.log"
    require_root true
  end

  test do
    require "socket"

    # Avoid the default `$HOME/.local/share/etserver` fifo directory, whose
    # ancestor checks open `/` for reading and fail inside the Linux sandbox.
    serverfifo = testpath/"etserver.fifo"
    port = free_port

    with_test_process(bin/"etserver", "--port", port.to_s, "--serverfifo", serverfifo, "--logtostdout") do
      Timeout.timeout(60) do
        loop do
          TCPSocket.open("127.0.0.1", port).close
          break
        rescue Errno::ECONNREFUSED
          sleep 1
        end
      end
    end
  end
end
