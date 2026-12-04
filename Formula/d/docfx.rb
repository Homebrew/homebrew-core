class Docfx < Formula
  desc "Tools for building and publishing API documentation for .NET projects"
  homepage "https://dotnet.github.io/docfx/"
  url "https://github.com/dotnet/docfx/archive/refs/tags/v2.82.0.tar.gz"
  sha256 "e7aa596c5fc0b5918cda1f427e6559e17aa2d3aa2e5d24af282011d0621ebef7"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2993bfc11af0e72cf55501e8deb63ca6da1d40316619121a1cb023d1019a25ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d018829d4840fb105e0f994f8cf6b0ee052095874a0c7b5af2b9a1885e14e62f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3e52dd76407ad6a3c80c82a3b95711efa90cc4a9f724309e46145915adf9316"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "816a8b0d4c54b65eda6b6f4f8b01c186184424bf4ea82980117ef072f83c9f72"
    sha256 cellar: :any,                 arm64_linux:       "156bb1744522a773b28c881d36fc0a724711d2ce2253955d2f6c471b4a4cacee"
    sha256 cellar: :any,                 x86_64_linux:      "956817c35e915dc1b0a52f4a93ba8f3487b1761e0a9d7dd1c77d3d79fdbf11a3"
  end

  depends_on "node" => :build
  depends_on "dotnet"

  deny_network_access!

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    cd "templates" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
    system "dotnet", "restore", "src/docfx", "--use-current-runtime",
           "-p:TargetFrameworks=net#{dotnet.version.major_minor}"
  end

  def install
    ENV["XDG_RUNTIME_DIR"] = buildpath
    # specify the target framework to only target the currently used version of
    # .NET, otherwise additional frameworks will be added due to this running
    # inside of GitHub Actions, for details see:
    # https://github.com/dotnet/docfx/blob/main/Directory.Build.props#L3-L5
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --no-restore
      --no-self-contained
      --output #{libexec}
      --use-current-runtime
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
      -p:Version=#{version}
      -p:TargetFrameworks=net#{dotnet.version.major_minor}
    ]

    cd "templates" do
      system "npm", "run", "build"
    end
    system "dotnet", "publish", "src/docfx", *args
    bin.install_symlink libexec/"docfx"
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    system bin/"docfx", "init", "--yes", "--output", testpath/"docfx_project"
    assert_path_exists testpath/"docfx_project/docfx.json", "Failed to generate project"
    assert_match "modern", shell_output("#{bin}/docfx template list")
  end
end
