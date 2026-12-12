class LocalsendCli < Formula
  desc "Terminal client for sending files between nearby devices"
  homepage "https://localsend.org"
  url "https://github.com/localsend/localsend/archive/refs/tags/v1.19.1.tar.gz"
  sha256 "cfcafb6d75f22bf204ecd91c25034addb3f893643600c9be1f8736a24dc41cad"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "34026f53d7d9f226bf5a7cded07b6b96a312f33ef1d5d7da283ad2136662096e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acb60c281dd730b54b1da676449c75d107c4de9cf89eaf9aae6975823ba09107"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3961b46d8a6f53b30822a386c42bded25ba786ff30d154c78c11566ed01f5f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ac73573d7fb0215f3ca5dda0aa434e3f922af05c9ebd0eb9fd2617a031cebfc"
    sha256 cellar: :any,                 arm64_linux:       "2022dbb2e001f47efc1cba061333f0f052aa2e5e942d4d768a4b3d91ea1ba38f"
    sha256 cellar: :any,                 x86_64_linux:      "27a02b25b2c70208a8c2f6fea75f312f5072e1ff749606060eda2dce18b90e3d"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
  end

  test do
    assert_match "localsend-cli #{version}", shell_output("#{bin}/localsend-cli --version")
    assert_match "Not a file or directory: missing.txt",
                 shell_output("#{bin}/localsend-cli send missing.txt 2>&1", 1)

    require "pty"
    require "socket"

    port = free_port
    config_home = testpath/"config"
    PTY.spawn({ "XDG_CONFIG_HOME" => config_home.to_s },
              bin/"localsend-cli", "--alias", "Homebrew Test", "--port", port.to_s) do |reader, writer, pid|
      deadline = Time.now + 30
      loop do
        break if begin
          Socket.tcp("127.0.0.1", port, connect_timeout: 1).close
          true
        rescue Errno::ECONNREFUSED
          false
        end

        raise "LocalSend CLI did not start its server" if Time.now > deadline

        sleep 0.2
      end

      identity = config_home/"localsend-cli/identity.pem"
      response = shell_output("curl --fail --silent --show-error --insecure --noproxy 127.0.0.1 --max-time 5 " \
                              "--cert #{identity} --key #{identity} " \
                              "https://127.0.0.1:#{port}/api/localsend/v2/info")
      assert_equal "Homebrew Test", JSON.parse(response).fetch("alias")
      assert_path_exists config_home/"localsend-cli/config.toml"
    ensure
      Process.kill("TERM", pid)
      reader.close
      writer.close
      Process.wait(pid)
    end
  end
end
