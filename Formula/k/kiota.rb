class Kiota < Formula
  desc "OpenAPI based HTTP Client code generator"
  homepage "https://aka.ms/kiota/docs"
  url "https://github.com/microsoft/kiota/archive/refs/tags/v1.40.0.tar.gz"
  sha256 "f66c645d71beb41ce356c89ada280a575919cdfa98003188498bb30b8c92d02f"
  license "MIT"
  head "https://github.com/microsoft/kiota.git", branch: "main"

  bottle do
    manifest_sha256 "658c646a9ea5f9b1c58098c46a17850b6c1fcbf46ef4fae7acfbe73c2dc14fca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0d813c0a8b7c911d34606cd7854a4ad39bedd453f4a4ab742a5a4b6eab91dd9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61a356acc30cd004f5fb0161f82a87d13e55d2086d51be12398a6493b36b298f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d151aa392b1ffeedf9eae34ae2063ebe939a68a994d1cc02fa133baa430c9370"
    sha256 cellar: :any,                 arm64_linux:       "26374888c9d5b4f7aef5457ef966df85af292823af1fbc102d87200a8183cebe"
    sha256 cellar: :any,                 x86_64_linux:      "0ff007b3983b12072a6636787de2573c50d8ea6b8f2711a4bbfb559c2c14733a"
  end

  depends_on "dotnet@10"

  allow_network_access! :test

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    # Ignore dotnet version specification and use homebrew one
    rm "global.json"

    system "dotnet", "restore", "src/kiota/kiota.csproj", "--use-current-runtime"
  end

  def install
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
    ENV["XDG_RUNTIME_DIR"] = buildpath

    dotnet = Formula["dotnet@10"]

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-self-contained
      --use-current-runtime
      -p:TargetFramework=net#{dotnet.version.major_minor}
      -p:PublishSingleFile=true
    ]
    args << "-p:Version=#{version}" if build.stable?

    system "dotnet", "publish", "src/kiota/kiota.csproj", *args
    (bin/"kiota").write_env_script libexec/"kiota", DOTNET_ROOT: dotnet.opt_libexec
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    assert_match version.to_s, shell_output("#{bin}/kiota --version")

    info_output = shell_output("#{bin}/kiota info")
    assert_match "Go         Stable", info_output
    assert_match "Python     Stable", info_output

    search_output = shell_output("#{bin}/kiota search github")
    assert_match(/apisguru::github.com\s+GitHub v3 REST API/, search_output)
  end
end
