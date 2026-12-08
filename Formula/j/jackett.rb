class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.112.tar.gz"
  sha256 "54ef9656bfe3d9fd40db07962a29762834f56ef339e42502b76ce18678fd88f3"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "47560e39cf86b27b2c2935d29d05c8fc7935b3ea90aa9cc2364075d8edd7072a"
    sha256 cellar: :any, arm64_golden_gate: "14f0522bfb38373b14ff8b763bd3e7d5aace82aa2621ed49201fe2c6e6a80244"
    sha256 cellar: :any, arm64_tahoe:       "304f943b82e179f1cafd52efdde00071dc356689282aa709dd9da4c374f44f71"
    sha256 cellar: :any, arm64_sequoia:     "cb59978da2eca951eb086faddd2703715736872340eaa7dcd256b4fe83e83715"
    sha256 cellar: :any, arm64_linux:       "cf4d7d690fb2a67d28c9257ce2b30d6d0169b0ed047e795e7dbcf32ab6f80afa"
    sha256 cellar: :any, x86_64_linux:      "bc8576ddbf1f618a4e10b6a77e27a5d765e66d3fab0f223d7902d5cb6983b239"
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
