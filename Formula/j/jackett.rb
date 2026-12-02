class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.77.tar.gz"
  sha256 "e086149d60aec02501845d105bd3a6e41537887405fb968870e0023d025359a8"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "4e1a02035247b0d68270992b17d21af3630b3366779d7f214e5a60dfbc580937"
    sha256 cellar: :any, arm64_golden_gate: "a556c2bd61a1abf0865e6487bf9dcc2ed15918ce68f0055221ea9063aac51895"
    sha256 cellar: :any, arm64_tahoe:       "6d0d56c0c286ad9863dd7c9f776518406a8d1a52232bede7f1fca15544e4776d"
    sha256 cellar: :any, arm64_sequoia:     "34d771350a08d69ebe245560e9c674d789e4a9a5dd4c26a27918fe8339913284"
    sha256 cellar: :any, arm64_linux:       "32ca81db1f079d6d8640248b37c8b8b70204794a702d083169020e88e110e846"
    sha256 cellar: :any, x86_64_linux:      "df830904d5aff53eebe7f1b886c21b16d1d2d62954cb0bc3144332e58ee28bf4"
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
