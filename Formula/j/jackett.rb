class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.84.tar.gz"
  sha256 "5acac24bc7d4775238a16dea275388753ecacb43e0cb3533d319a6fe20c66c0b"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "5d3c6ce99449515628c923a462019f4c0064ba7cd1b8f47c0dc77e24933e3d0a"
    sha256 cellar: :any, arm64_golden_gate: "d29dab00bdd1203628fb0e6dc49f148747a7bfd5a4ef8eddfe6e46625152480d"
    sha256 cellar: :any, arm64_tahoe:       "9dba46d7139eb4f32becf1ec545369df48bb8fe3951258f397f17bed40d45635"
    sha256 cellar: :any, arm64_sequoia:     "1da784c2bb5929cd9f193c2ad98760f6b4d6b2e490157bd9b055b0842bfa9174"
    sha256 cellar: :any, arm64_linux:       "dc638205207c8208c7dab7d054975fbad5180f480706ae26b5963ee1f4b6ee7e"
    sha256 cellar: :any, x86_64_linux:      "e7c8138e8fd17657594a628e3d98dbf9a2fbe26a477877a1609e0c858b979029"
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
