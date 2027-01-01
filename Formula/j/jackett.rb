class Jackett < Formula
  desc "API Support for your favorite torrent trackers"
  homepage "https://github.com/Jackett/Jackett"
  url "https://github.com/Jackett/Jackett/archive/refs/tags/v0.25.388.tar.gz"
  sha256 "78f6d6521603258f5a7fc5f9e08934aa7928409c7a5b613a6746f66bf68ffa13"
  license "GPL-2.0-only"
  head "https://github.com/Jackett/Jackett.git", branch: "master"

  bottle do
    manifest_sha256 "4b25694baca828281453bf4c8ea2b447ed94a708a11525857002a6286d9ce0d3"
    sha256 cellar: :any, arm64_golden_gate: "afa1d75fea022ffd7a8d3066cc224fcd2b7848e5c77251e2e6b266f0f61e5517"
    sha256 cellar: :any, arm64_tahoe:       "b7cd882ef01d322891dcd5dab8fe383a7641095fc61085ea86ea854645b221cf"
    sha256 cellar: :any, arm64_sequoia:     "19bfcc2bb7a0f1f8195ede86b7bb25ecfcec4ccf605f80f7eff2252776155d78"
    sha256 cellar: :any, arm64_linux:       "d0afc0ce2c67c22ef98fe4a7de20891e76200e18c6ccba4d272ada8e1524c99a"
    sha256 cellar: :any, x86_64_linux:      "9d7663c2f4e183c07cfa26b7680c7bda7e6112e800897c9cc30da77fd565f86a"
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
