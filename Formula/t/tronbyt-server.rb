class TronbytServer < Formula
  desc "Manage your apps on your Tronbyt (flashed Tidbyt) completely locally"
  homepage "https://github.com/tronbyt/server"
  url "https://github.com/tronbyt/server/archive/refs/tags/v2.7.1.tar.gz"
  sha256 "1ac19da9b3d981c28604484d3414cb98bdd6079219d131801750040a0c426ebe"
  license "Apache-2.0"
  head "https://github.com/tronbyt/server.git", branch: "main"

  bottle do
    manifest_sha256 "027cbd0af9d676adc941ad7035ea11795e13751827911bc71d709e5a19f6c527"
    sha256 cellar: :any, arm64_golden_gate: "92c5189018cf28cab29f942dd7cd8bfaa53ea6d8d0ab6f25a28d1dab6c98ba66"
    sha256 cellar: :any, arm64_tahoe:       "f20b438dadfd61ebb853356ce29d9826aba05ab4ed340368534683f442b1e192"
    sha256 cellar: :any, arm64_sequoia:     "ae43383af64f60372a0dc2b4f296e1d3cb039f7a1f291a09d8576389eeeb6952"
    sha256 cellar: :any, arm64_linux:       "14aa41fc851cd0678803546840a9c50fb67af97826303c57c0287edd2195368f"
    sha256 cellar: :any, x86_64_linux:      "827f0f991f388b7ba997623dfa4172e534785c587e60bcabe0331c299516a627"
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
