class Tunnelite < Formula
  desc "Secure tunneling to local applications"
  homepage "https://tunnelite.com"
  url "https://github.com/cristipufu/tunnelite/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "9aed032b15e9d72effeae5f14cb93738e02df0e02c4191327e1d43a79aaea77e"
  license "MIT"
  head "https://github.com/cristipufu/tunnelite.git", branch: "master"

  bottle do
    manifest_sha256 "73bbf1fa7b5691e2d97a5123d89e44a61c0af8f0e62cbe6a249ce7204b307136"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6d00aae061f5fbedb6bbb00b272eac2fa4dd0380fad27a40953050d2b6c5183"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "47e531f4184aede3cd9fd169c4fb1a9c07600cf42b00d20a514dace4b1880ec2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c49193587aa25896e43b8623264bd512f3a6270a27911ef9f0ec2f48a34c2aa8"
    sha256 cellar: :any,                 arm64_linux:       "af59df5aeb75bf01f3654d0df5ed2c9eff3f6ad17d0cb5643e16c2de11fc7f83"
    sha256 cellar: :any,                 x86_64_linux:      "853b9853b02ce48756a6790a6678a02937e0318396aa2779e306589ee8a07bb7"
  end

  depends_on "dotnet@10"

  deny_network_access!

  def fetch
    system "dotnet", "restore", "src/Tunnelite.Client/Tunnelite.Client.csproj", "--use-current-runtime"
  end

  def install
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
    ENV["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = "1"
    # .NET's user-scoped named mutexes need a writable runtime directory on Linux.
    ENV["XDG_RUNTIME_DIR"] = buildpath

    dotnet = dep("dotnet").to_formula
    # Force a single MSBuild node: worker-node sockets are denied by the macOS sandbox (Homebrew/brew#23920)
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{bin}
      --no-restore
      --no-self-contained
      --use-current-runtime
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(bin)}
      -p:DebugType=None
      -p:PublishSingleFile=true
      -p:Version=#{version}
    ]
    system "dotnet", "publish", "src/Tunnelite.Client/Tunnelite.Client.csproj", *args
    # Rename to match https://github.com/cristipufu/tunnelite/blob/master/.github/workflows/release.yml
    mv bin/"Tunnelite.Client", bin/"tunnelite"
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    assert_match version.to_s, shell_output("#{bin}/tunnelite --version")
    shell_output("#{bin}/tunnelite ftp://localhost:1 2>&1", 1)
  end
end
