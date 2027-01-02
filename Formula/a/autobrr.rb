class Autobrr < Formula
  desc "Modern, easy to use download automation for torrents and usenet"
  homepage "https://autobrr.com/"
  url "https://github.com/autobrr/autobrr/archive/refs/tags/v1.95.0.tar.gz"
  sha256 "15053c2cad42d91cd5e8782710fee41c9470770290fe63066ac01db53c65a37f"
  license "GPL-2.0-or-later"
  head "https://github.com/autobrr/autobrr.git", branch: "develop"

  bottle do
    manifest_sha256 "074872810225fe8a389a03d035a1d080a42d0169f1efc41e37b0bae349a6e1ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1dac2e65c0be21754c7e6c696f22266a41c92ba25c9cb6474343a71c0b49e661"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "249e02a406d75ae1ae6d6c6c7eda00e26b40e9f89d5497f64884c684df6a22ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4dd41911a49e52be8beefc1a853b6f342f1f29c6cdd3034563ef7345c7f2df94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b50a2ec3f841ebc7142bb33830944d9d5b2d7b507cf354727281f8493a06bf70"
    sha256 cellar: :any,                 x86_64_linux:      "8d88395d0de58f86ae3dc0bbbd1fbadef3e085597fc53319afdd8e3fcc9e8189"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  allow_network_access! :test

  def fetch
    system "pnpm", "with", "current", "--dir", "web", "fetch"
    system "go", "mod", "download"
  end

  def install
    system "pnpm", "--offline", "with", "current", "--dir", "web", "install", "--frozen-lockfile"
    system "pnpm", "with", "current", "--dir", "web", "run", "build"

    system "go", "build", *std_go_args(output: bin/"autobrr", ldflags: :goreleaser), "./cmd/autobrr"
    system "go", "build", *std_go_args(output: bin/"autobrrctl", ldflags: :goreleaser), "./cmd/autobrrctl"

    (var/"autobrr").mkpath
  end

  service do
    run [opt_bin/"autobrr", "--config", var/"autobrr/"]
    keep_alive true
    log_path var/"log/autobrr.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/autobrrctl version")

    port = free_port

    (testpath/"config.toml").write <<~TOML
      host = "127.0.0.1"
      port = #{port}
      logLevel = "INFO"
      checkForUpdates = false
      sessionSecret = "secret-session-key"
    TOML

    with_test_process(bin/"autobrr", "--config", testpath/"") do
      sleep 4
      system "curl", "-s", "--fail", "http://127.0.0.1:#{port}/api/healthz/liveness"
    end
  end
end
