class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.118.tar.gz"
  sha256 "32798e2a0318e7d73f8faf61989d146da434ab60259c4568606e2d84438dd379"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "4ff00d00d8de5b983292105b725792d719623b2e46188a81356576bf9a989be1"
    sha256 cellar: :any, arm64_golden_gate: "1497335f0b06d6082783db70ab89ca54571bfde46946b8c3168eef092baba6ad"
    sha256 cellar: :any, arm64_tahoe:       "fd5faab722171d3664b8c63c27eed8794f3aa769ffccf239ee0bc569701688d6"
    sha256 cellar: :any, arm64_sequoia:     "25dbdfadd3c936819602be6c69f5dde522888104b7c81064cbae8197110465a7"
    sha256 cellar: :any, arm64_linux:       "2e7b7f339b7a4dc11161ffffd5022463c476847e0a402ae88c820171de91eccd"
    sha256 cellar: :any, x86_64_linux:      "324a63a1a5e8e49b4e9b3879ba5756af24a2415e7c50cb755e703101e1cd2138"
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
