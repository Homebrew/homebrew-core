class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.66.tar.gz"
  sha256 "984c06cb0a7d17371f7a9dc87232abfc29ebba7d53017f506db22a413ed152b9"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "40cac6fe07e257cc58044b022521a75e6f9ea72371ddffd08a5709d5e0098ff3"
    sha256 cellar: :any, arm64_golden_gate: "53469cf25efeafd142f63325ee07938619ba287c8fec9399988b9c12dd7eff04"
    sha256 cellar: :any, arm64_tahoe:       "e59537047b176b26dd2aa0ad6b279b76965912426907e7ba1e6ec3f0c6b7340a"
    sha256 cellar: :any, arm64_sequoia:     "513789113ad7a785f84a76de8486f29f277ebd2569c9e795bae367ed3bd30cf2"
    sha256 cellar: :any, arm64_linux:       "4bad871bcef0be108d059566fd9ee8cce54ad4b7d9b28e02f55631b756d32bd2"
    sha256 cellar: :any, x86_64_linux:      "8d9432f8d0244b167fbc848346117c40689ac7463c841c6576d414659c653f0c"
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
