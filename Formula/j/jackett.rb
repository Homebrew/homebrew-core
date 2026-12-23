class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.257.tar.gz"
  sha256 "bfce015ec3657120a5bc38ca86a0c8dc4cbd33997eb2725fe5cf2c2c9a556307"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "ddb5662aeda24ccf40c8ae7168ee979370c96ae8e1bf8c3f965ac604f8a6db3f"
    sha256 cellar: :any, arm64_golden_gate: "b2be6e827608a1dff33f80ee5479de066cb3106da6db32b27e80a8ac0f0d2eec"
    sha256 cellar: :any, arm64_tahoe:       "1d892efb293692db78297dbf277c49d7944fd3f4c94062c230d80f343031a1c9"
    sha256 cellar: :any, arm64_sequoia:     "33c101548487a0c057dad7debddb40ff4cd31410ec2c3f43e21712ef5b650667"
    sha256 cellar: :any, arm64_linux:       "688a2e6c5230eaa5f6c8637628873328a40ccbd3af266611555ce6fc9b0facb3"
    sha256 cellar: :any, x86_64_linux:      "359b4e91964ce4e6d948ddb046409cd150da546f2589ab9d95f653df450cff98"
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
