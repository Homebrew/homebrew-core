class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.153.tar.gz"
  sha256 "362a92e0f68fd57bae6864bff18cda20e50906a1619c5475eec40ef742828932"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "ae02c76c695412cd411deb373e93cb279ef27a06820a0efe7c805b36aaf75398"
    sha256 cellar: :any, arm64_golden_gate: "ef1893d71af99ffd544d155d85f638894dcb4d3edbd3450d4623029d736a30ad"
    sha256 cellar: :any, arm64_tahoe:       "dc407b9100941ef6bbd07c39c927fc207e2a9ff86ae2990fcc0a7f0d7e8be761"
    sha256 cellar: :any, arm64_sequoia:     "203b01985edc77446d5fd2894709a80d5c127b38e246e3aff0881e1291b6b267"
    sha256 cellar: :any, arm64_linux:       "7a1ec518cbba38aa0117eb567920922672f6cb21cae4cbe21a3e705a4ad5e778"
    sha256 cellar: :any, x86_64_linux:      "d349c4a1342ed7332909078400a4d10826b402fab705df88ca29b714cb0a0b39"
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
