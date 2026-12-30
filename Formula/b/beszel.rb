class Beszel < Formula
  desc "Lightweight server monitoring with historical data, Docker stats, and alerts"
  homepage "https://beszel.dev"
  url "https://github.com/henrygd/beszel/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "ce0e946c40782b742d3268a1e91a460c5dd851750f416d951268d9fc77d88d01"
  license "MIT"
  head "https://github.com/henrygd/beszel.git", branch: "main"

  bottle do
    manifest_sha256 "90af371ea61b1a41987cea4befca162edf78b801cfd1aa9d0b06100058b32822"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c62856f040ad0086e342d200b67ce460bc4fb552a2aea90e3aefb3fa08ca5f22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c62856f040ad0086e342d200b67ce460bc4fb552a2aea90e3aefb3fa08ca5f22"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c62856f040ad0086e342d200b67ce460bc4fb552a2aea90e3aefb3fa08ca5f22"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "53b155f1421a4a44bd3cd046caf2af458a229f361412e628bb3e620bc594ff17"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ca6988bc3cceab4bc1cb2999edb35f6f5e65ad980bb8e3de539e083f5f1f84b0"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    cd "internal/site" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
  end

  def install
    cd "internal/site" do
      system "npm", "--offline", "run", "build"
    end

    ENV["CGO_ENABLED"] = "0"
    ENV["GOPROXY"] = "off"
    system "go", "build", *std_go_args(tags: "no_self_update"), "./internal/cmd/hub"

    (var/"lib/beszel").mkpath
  end

  service do
    run [opt_bin/"beszel", "serve", "--http=127.0.0.1:8090", "--dir=#{var}/lib/beszel"]
    keep_alive true
    log_path var/"log/beszel.log"
    error_log_path var/"log/beszel.log"
  end

  test do
    assert_match "self-update is disabled in this build; use your package manager to update",
                 shell_output("#{bin}/beszel update 2>&1", 1)

    port = free_port
    url = "http://127.0.0.1:#{port}"
    log = testpath/"beszel.log"
    dir = testpath/"beszel_data"
    with_test_process(bin/"beszel", "serve", "--http", "127.0.0.1:#{port}", "--dir", dir, [:out, :err] => log.to_s) do
      30.times do
        break if log.read.include?("Server started at")

        sleep 1
      end
      assert_match "Server started at", log.read
      system bin/"beszel", "health", "--url", url
      assert_match "<title>Beszel</title>", shell_output("curl -fsS #{url}")
      assert_path_exists dir/"data.db"
    end
  end
end
