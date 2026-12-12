class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.143.tar.gz"
  sha256 "c4730a9108c83f635209d7b1b05077b3731b1e161937350d905c01c2f451759a"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "7d24dc329fa6e4afe3cdf7369de4ad03d05543bd6625ca88ab1a824036cb1997"
    sha256 cellar: :any, arm64_golden_gate: "007cb26cc2235805d508cdcdec6a700fa043bb09609ab0865434f5e30421466f"
    sha256 cellar: :any, arm64_tahoe:       "04b4d01823bf55216026fad31d782626ba385d6bdd8c52ac5008a94b23bc3125"
    sha256 cellar: :any, arm64_sequoia:     "3515bd9a3fa6ed52eed4f39a1d197a5b507d4dafaf366c0a4c1cbba68c255a56"
    sha256 cellar: :any, arm64_linux:       "ee296eec0a8e880b1714baa53d0b9001341908dbcff6a48c9733c30e138f490a"
    sha256 cellar: :any, x86_64_linux:      "13ece1285c4ce6455c3b7d1e8ccaad65b4fc6df0eb64e2e8f18a4073203079e5"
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
