class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.232.tar.gz"
  sha256 "d099bf95e8ed407099249c29f3a22eb20aea01240d99e5066215ac2ef85fc164"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "5518dfb9f96787467fb4873479eab49c5777c3938f6190befd688773aa7ccf8d"
    sha256 cellar: :any, arm64_golden_gate: "35a35a92d989c337725c380b455ee889ee99cd341d408b0579b2d6d93a9fed12"
    sha256 cellar: :any, arm64_tahoe:       "ec70dbe3d8548a10bc00c2cc9b2066772da1d92175fabd3fdbe34cc6f252cd8a"
    sha256 cellar: :any, arm64_sequoia:     "5c4ec2838fbc0f6a451a33fe645d2bf80449277b27026cc4b0632ce8f47b11a4"
    sha256 cellar: :any, arm64_linux:       "a01f3c2ecf1d1da56f65f4848480b5ed88e7789590b928273b7fb0102294e812"
    sha256 cellar: :any, x86_64_linux:      "3ed4dbe61bd0f43e8f7b27f9bbca972becfaa9f2adea7cb2ae98deae05a8ccff"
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
