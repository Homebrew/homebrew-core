class Et < Formula
  desc "Remote terminal with IP roaming"
  homepage "https://mistertea.github.io/EternalTerminal/"
  url "https://github.com/MisterTea/EternalTerminal/archive/refs/tags/et-v7.1.1.tar.gz"
  sha256 "7f5ab26f5cc18e66184d806648a2437c447b549ca106a7e6107f793435e39270"
  license "Apache-2.0"
  revision 2

  bottle do
    manifest_sha256 "f7576660e537956d6f5b0a4fd5948dfc74e3859625ffd94b32ebc4777a65fa31"
    sha256 cellar: :any, arm64_golden_gate: "5d54de4b3f154011dae1022eba0fd13cc769c8efd511559d04875b659b100a75"
    sha256 cellar: :any, arm64_tahoe:       "9e0434fd16272c1420f1c93c4bcff91737d7141f758a51f402ed2bb8e0a6fbed"
    sha256 cellar: :any, arm64_sequoia:     "42ed224affc3eaeb9343616a718a633998347aae0e5c92410e1b6dc627b02052"
    sha256 cellar: :any, arm64_linux:       "177839efe54b3ecc9daf4d4ace433530fa0ef4a46b5d8cfd0826493f68d2ee4f"
    sha256 cellar: :any, x86_64_linux:      "07db6900cec01b02ebb54713eea638ae5ddc7895b40f64ada3fc749b967d6a62"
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
