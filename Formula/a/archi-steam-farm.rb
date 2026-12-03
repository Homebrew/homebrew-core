class ArchiSteamFarm < Formula
  desc "Application for idling Steam cards from multiple accounts simultaneously"
  homepage "https://github.com/JustArchiNET/ArchiSteamFarm"
  url "https://github.com/JustArchiNET/ArchiSteamFarm.git",
      tag:      "7.0.0.11",
      revision: "87e558562a422055327176f425d29ac44a828783"
  license "Apache-2.0"
  head "https://github.com/JustArchiNET/ArchiSteamFarm.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e6e16c9271c11bbb3fc71c917de0f70fbfdeccc4a918e7df2ba9db1265f03ed4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30c5b0910da1587cd63841ce24aa946583585b8c4187a97417b140aa2c70d504"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a157c2913882452962824dde000013f7f7889daecf72c3432cd8e3c5e05c264"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c253d8ab4c09a197e23bf68ff3167b380e4a075dd1100e726b2023adb761bcf"
    sha256 cellar: :any,                 arm64_linux:       "e815d3fbc97644e03b69d6202150bd40f9df14c924b937091092472c0c844653"
    sha256 cellar: :any,                 x86_64_linux:      "6eb6787410e9d4efb687c4d3f66eeeaaaa46d7fbf9d8437377d96ee31807d8dd"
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
