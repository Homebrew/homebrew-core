class TronbytServer < Formula
  desc "Manage your apps on your Tronbyt (flashed Tidbyt) completely locally"
  homepage "https://github.com/tronbyt/server"
  url "https://github.com/tronbyt/server/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "bb864129859b10906eb7a4ee8b695891eab17c7a4532c62e868cf39785dd0ee7"
  license "Apache-2.0"
  head "https://github.com/tronbyt/server.git", branch: "main"

  bottle do
    manifest_sha256 "6f050697373802ecb15a06ade393495fa9220f90ee244e665646ca823f801b09"
    sha256 cellar: :any, arm64_golden_gate: "16ffacdddaa0f437b80daa2b10f496663f5ab528fde64dcd458eba8097ec6003"
    sha256 cellar: :any, arm64_tahoe:       "a074a730e8a5a8b1c0f092cf65129fab3c5547f6057bfee70012d955f7dfc3b1"
    sha256 cellar: :any, arm64_sequoia:     "7924c8d61352a02e80a589bfd2f826e4dc9a6379eb3017a0d52fd70deb2951f9"
    sha256 cellar: :any, arm64_linux:       "49ad6f8143a03e60df35fb04b5b8b60bf6ed5dc507cdb7f59e0bcb5dd318c76f"
    sha256 cellar: :any, x86_64_linux:      "4eaf637c43f087e35df138dacd80029c587c042bbc4599bed43cb466e9828e12"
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
