class TronbytServer < Formula
  desc "Manage your apps on your Tronbyt (flashed Tidbyt) completely locally"
  homepage "https://github.com/tronbyt/server"
  url "https://github.com/tronbyt/server/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "2925ce26f3777f1036a589baaed8b43638401ec23024822734d7f87b4af514d3"
  license "Apache-2.0"
  head "https://github.com/tronbyt/server.git", branch: "main"

  bottle do
    manifest_sha256 "1ee7eb91c567729a06e5740c3966a955934b5c035575c04538d6fdb0d90cf864"
    sha256 cellar: :any, arm64_golden_gate: "1a460d0c0536b0c260e9eb6cb5145aeecc1e065be43ae18b27c25da2f5281930"
    sha256 cellar: :any, arm64_tahoe:       "448302c65b4b8a39a27da0a5efd1726a88f30fec10a9a2f67e1b126797365e69"
    sha256 cellar: :any, arm64_sequoia:     "7bc976bd0ecf43e42d35a7f1ad127b1a0523dfb7f5c7515d9d7aa1dcfdf15de8"
    sha256 cellar: :any, arm64_linux:       "9ac9e149c4f6f130d60115daeb49a3afbc5f8bc4171c612c19bd971494b901be"
    sha256 cellar: :any, x86_64_linux:      "f54e01aeda35b13d330936a6a635ba3769ce07e1dd63efb2714e6657d1417464"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "webp"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[
      -X tronbyt-server/internal/version.Version=#{version}
      -X tronbyt-server/internal/version.BuildDate=#{time.iso8601}
    ]
    ldflags << "-X tronbyt-server/internal/version.Commit=#{Utils.git_short_head}" if build.head?
    system "go", "build", *std_go_args(ldflags:), "./cmd/server"
  end

  post_install_steps do
    mkdir_p "tronbyt-server", base: :var
    unless_path_exists "tronbyt-server/.env", base: :var do
      write_file "tronbyt-server/.env", <<~EOS, base: :var
        # Add application configuration here.
        # For example:
        # LOG_LEVEL=INFO
      EOS
    end
  end

  def caveats
    <<~EOS
      Application configuration should be placed in:
        #{var}/tronbyt-server/.env
    EOS
  end

  service do
    run opt_bin/"tronbyt-server"
    keep_alive true
    log_path var/"log/tronbyt-server.log"
    error_log_path var/"log/tronbyt-server.log"
    working_dir var/"tronbyt-server"
  end

  test do
    port = free_port
    log_file = testpath/"tronbyt_server.log"
    (testpath/"data").mkpath
    File.open(log_file, "w") do |file|
      pid = spawn(
        {
          "PRODUCTION"   => "0",
          "TRONBYT_PORT" => port.to_s,
        },
        bin/"tronbyt-server",
        out: file,
        err: file,
      )
      sleep 5
      30.times do
        sleep 1
        break if log_file.read.include?("Listening on TCP")
      end
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
