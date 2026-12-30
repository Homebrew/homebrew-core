class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.360.tar.gz"
  sha256 "e9054534614795afbefbad03e94228e7f8314b96f346de407c1449259435bd32"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "63974688b1fad88a603f1f4916ba41d3644fd0ec50e13081186ce939b7b737a6"
    sha256 cellar: :any, arm64_golden_gate: "f2e8cb46c3b66f29a6dbf8ecd69af05c0b3810eaab0cf96018e20063d2708318"
    sha256 cellar: :any, arm64_tahoe:       "83eeebd17b8d89483f83bb29437e862e5d3359e499113f7bcdecb785adf406b6"
    sha256 cellar: :any, arm64_sequoia:     "2d13436190ceb39fafe5b9f1b70326126fcc3aec73050c603c4be49de46ab8d5"
    sha256 cellar: :any, arm64_linux:       "5838dcd4e4ca9ad5677469f4af86e6b264300009dbb4a842efb842f79e22fe5c"
    sha256 cellar: :any, x86_64_linux:      "b96a3b2055fefc21c15d54293ae6068cc825f7297dcdc51715387a8030ac9008"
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
