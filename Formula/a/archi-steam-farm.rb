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
    manifest_sha256 "3005239cfb26ea40a1b696a3a265c461bb7144fa092e85042ceb1f1af569fdc1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "260e57d6868188f008612a715f2fdb259e28a7d07a945adff25ed0261d1b3847"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c3d6cf4cb1120fef39c60cef9a63614c4e6ac00d46051394995ae735fb1faad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fa28dbd593452df8cf1e6d42e3d4280922fbb36a213e3259bbb74fc29d21b8f1"
    sha256 cellar: :any,                 arm64_linux:       "e0355e6fd5328743f65c5f2b589ca433409974bcee9a7eca9841b6767a8a2942"
    sha256 cellar: :any,                 x86_64_linux:      "2c8a937ae7279b2a03e225304094307fb47f5457e3aec8675ea29b08cc9e65e1"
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
