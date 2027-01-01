class ArchiSteamFarm < Formula
  desc "Application for idling Steam cards from multiple accounts simultaneously"
  homepage "https://github.com/JustArchiNET/ArchiSteamFarm"
  url "https://github.com/JustArchiNET/ArchiSteamFarm.git",
      tag:      "7.0.1.10",
      revision: "784b41ab88c2348e77a05b19ffa57a0d37496a89"
  license "Apache-2.0"
  head "https://github.com/JustArchiNET/ArchiSteamFarm.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f8da7ef1753c51171611eb3ad72923ab4a9d8560be7b347e472aa5efbe4a07f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "beae67583897828fb495b8c83a392f04afca4ee65e1b56ff1e05936a7c24d3dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7bc380c6d8408a23da9d3403fdaae01ab914b1c4473bae75d88e2d4ee535fcf9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5416c49ebc23d5ac8e110b9f9334af7ec714949afd4604161cb668cc94c31867"
    sha256 cellar: :any,                 arm64_linux:       "b6948aa33d176ff5b8056a6e61e88024c27b781fc7ee578675d2ec997535f74e"
    sha256 cellar: :any,                 x86_64_linux:      "d9ef423a72f71223c45c0022d23fc690d3c94370d4ef003d12c01e06599841f7"
  end

  depends_on "node" => :build
  depends_on "dotnet"

  deny_network_access!

  def plugins
    %w[
      ArchiSteamFarm.OfficialPlugins.ItemsMatcher
      ArchiSteamFarm.OfficialPlugins.MobileAuthenticator
    ]
  end

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    system "npm", "ci", "--prefix", "ASF-ui"
    system "dotnet", "restore", "ArchiSteamFarm", "--use-current-runtime",
           "-p:TargetFrameworks=net#{dotnet.version.major_minor}"
    plugins.each do |plugin|
      system "dotnet", "restore", plugin, "--use-current-runtime",
             "-p:TargetFrameworks=net#{dotnet.version.major_minor}"
    end
  end

  def install
    ENV["XDG_RUNTIME_DIR"] = buildpath

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --no-restore
      --no-self-contained
      --use-current-runtime
    ]
    asf_args = %W[
      --output #{libexec}
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
    ]

    system "npm", "run-script", "deploy", "--prefix", "ASF-ui"

    system "dotnet", "publish", "ArchiSteamFarm", *args, *asf_args
    plugins.each do |plugin|
      system "dotnet", "publish", plugin, *args, "--output", libexec/"plugins"/plugin
    end

    bin.install_symlink libexec/"ArchiSteamFarm" => "asf"
    etc.install libexec/"config" => "asf"
    rm_r(libexec/"config")
    libexec.install_symlink etc/"asf" => "config"
  end

  def caveats
    <<~EOS
      ASF config files should be placed under #{etc}/asf/.
    EOS
  end

  test do
    Open3.popen2("#{bin}/asf") do |_, stdout, wait_thr|
      assert_match version.to_s, stdout.gets("\n")
    ensure
      Process.kill("TERM", wait_thr.pid)
    end
  end
end
