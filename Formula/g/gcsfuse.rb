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
    manifest_sha256 "9dedd68821265c98b80441f4a04282c8e9fc614808752af4f92f7632bc746263"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "717691d5d3f907e7199447610d2066050d890b3bfda49e5fadbae76348c5c54b"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "e2408d7480342f46d6683ecd161680f2f0e4b4f9ffe8ba58fec42d2971cbe103"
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
