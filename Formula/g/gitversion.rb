class Gitversion < Formula
  desc "Easy semantic versioning for projects using Git"
  homepage "https://gitversion.net/docs/"
  url "https://github.com/GitTools/GitVersion/archive/refs/tags/7.0.2.tar.gz"
  sha256 "785e03956232fa7b87ed7d9fc6b93b3a03919b75c91d8108db0c3ef3a1afad1b"
  license "MIT"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "99937b44e38db45c5d4fd7d5c7883ad00f9a4cff453edfd0ceb04056fbf52ad9"
    sha256 cellar: :any, arm64_golden_gate: "5c4a41e72689ab6e393ea10674a3f9805103f619960275f297db233599cb16ec"
    sha256 cellar: :any, arm64_tahoe:       "1c55929ea8b6eaa5e6d306383832b26d4242419d70eb6a71401aba07e7fcd918"
    sha256 cellar: :any, arm64_sequoia:     "b9b1b3a608c797fa9a166e05a57b592954674f0d3bf43706e8ab2dab4b11ac40"
    sha256 cellar: :any, arm64_linux:       "4f2cdfef2fdbbd74db1ee2211b6605e38cc3be3812bfcf6de8eecda71f6ff5dc"
    sha256 cellar: :any, x86_64_linux:      "9e66014c788004513ef3f13334789dc4f62c30677f07fc62bd2d6d8b3066d79e"
  end

  depends_on "dotnet"
  depends_on "openssl@4"

  deny_network_access!

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    # GitVersion uses a global.json file to pin the latest SDK version, which may not be available
    File.rename("global.json", "global.json.ignored")

    system "dotnet", "restore", "src/GitVersion.App/GitVersion.App.csproj", "--use-current-runtime"
  end

  def install
    ENV["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = "1"
    ENV["XDG_RUNTIME_DIR"] = buildpath

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-restore
      --no-self-contained
      --use-current-runtime
      -p:PublishSingleFile=true
      -p:Version=#{version}
    ]

    system "dotnet", "publish", "src/GitVersion.App/GitVersion.App.csproj", *args
    env = { DOTNET_ROOT: "${DOTNET_ROOT:-#{dotnet.opt_libexec}}" }
    # Ensure OpenSSL is available for cryptography operations on Linux
    if OS.linux?
      openssl_lib = dep("openssl").opt_lib
      env["LD_LIBRARY_PATH"] = "#{openssl_lib}:${LD_LIBRARY_PATH}"
    end
    (bin/"gitversion").write_env_script libexec/"gitversion", env
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    # Circumvent GitVersion's build server detection scheme:
    ENV["GITHUB_ACTIONS"] = nil
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which test containers may lack
    ENV["XDG_RUNTIME_DIR"] = testpath

    (testpath/"test.txt").write("test")
    system "git", "init"
    system "git", "config", "user.name", "Test"
    system "git", "config", "user.email", "test@example.com"
    system "git", "add", "test.txt"
    system "git", "commit", "-q", "--message='Test'"
    assert_match '"FullSemVer": "0.0.1-1"', shell_output("#{bin}/gitversion --output json")
  end
end
