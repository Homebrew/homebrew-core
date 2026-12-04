class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.89.tar.gz"
  sha256 "ddde0bcfe2780ae78e81620d9417f54acc427e4124b8d63d7e25c158cb7b4636"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "9437cd002e0cecb43d94ccaac1974d5cc092521c786b60a3945d42e84a510a37"
    sha256 cellar: :any, arm64_golden_gate: "6a1650e286c2dc5d05693f6c646535857c9f93c922c57993ec0aea47fc7f1da8"
    sha256 cellar: :any, arm64_tahoe:       "cb3953b1b6f9da2e879d88a52e5f969dd5a1dd78566c7cd5321cd8219a35c003"
    sha256 cellar: :any, arm64_sequoia:     "c239419f9d2034ca0ca9961f3ed4a5aab2c7301be7f1bab20df45ddfc4501dbd"
    sha256 cellar: :any, arm64_linux:       "c00c8220770378e1911b981265aaadda6def0e9816d70e0ac8b194e9b4e247ad"
    sha256 cellar: :any, x86_64_linux:      "3cee51ec5dcac0611a7d79549139b3d906169a7a1043a8074b27d55d02465ea5"
  end

  depends_on "dotnet@10"

  allow_network_access! :test

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath

    system "dotnet", "restore", "src/Jackett.Server", "--use-current-runtime"
  end

  def install
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
    ENV["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = "1"
    ENV["XDG_RUNTIME_DIR"] = buildpath

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-self-contained
      --use-current-runtime
    ]
    if build.stable?
      args += %W[
        /p:AssemblyVersion=#{version}
        /p:FileVersion=#{version}
        /p:InformationalVersion=#{version}
        /p:Version=#{version}
      ]
    end

    system "dotnet", "publish", "src/Jackett.Server", *args

    (bin/"jackett").write_env_script libexec/"jackett", "--NoUpdates",
      DOTNET_ROOT: "${DOTNET_ROOT:-#{dotnet.opt_libexec}}"
  end

  service do
    run opt_bin/"jackett"
    keep_alive true
    working_dir opt_libexec
    log_path var/"log/jackett.log"
    error_log_path var/"log/jackett.log"
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    assert_match(/^Jackett v#{Regexp.escape(version)}$/, shell_output("#{bin}/jackett --version 2>&1; true"))

    port = free_port

    with_test_process(bin/"jackett", "-d", testpath, "-p", port.to_s) do
      sleep 15
      assert_match "<title>Jackett</title>", shell_output("curl -b cookiefile -c cookiefile -L --silent http://localhost:#{port}")
    end
  end
end
