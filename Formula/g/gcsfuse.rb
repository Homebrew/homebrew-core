class Gcsfuse < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.2.0.tar.gz"
  sha256 "d728c9ce4f81d432f825cb1068bddb89c6d883a990b00b26b1f6f29c1ca70eaf"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "ea7ddf44e54521935c3e9154bee9d7d7cae8146c65536521421c9ef64cd41eca"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "9d140d7f3c08458440fd08dd60ef95057f6b6361b70ce57059120a402e45e8ef"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "2df3d23b42809afc682e9294c8b3796dba47235d81a7cc05bf1f737750209085"
  end

  depends_on "go" => :build
  depends_on "libfuse"
  depends_on :linux # on macOS, requires closed-source macFUSE

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # `build_gcsfuse` builds with its own temporary GOPATH;
    # keep using the module cache populated in `fetch`.
    ENV["GOMODCACHE"] = "#{ENV.fetch("GOPATH")}/pkg/mod"

    # Build the build_gcsfuse tool.
    system "go", "build", "./tools/build_gcsfuse"

    # Use that tool to build gcsfuse itself.
    gcsfuse_version = build.head? ? Utils.git_short_head : version.to_s
    system "./build_gcsfuse", buildpath, prefix, gcsfuse_version
  end

  test do
    system bin/"gcsfuse", "--help"
    system sbin/"mount.gcsfuse", "--help"
  end
end
