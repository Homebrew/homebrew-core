class Gcsfuse < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "2601612034c72989c219cfafb1654c3e996e7b0ff03dec32e8258497d8539685"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "c5b6d4d1ee225225ec3b93160814c03db9715cf3b0be77b711a040912d23fb9d"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "bc9b6fd8c9158fc0cd211ed264a28471f7bfb00778ea2763242d80dd27f527b8"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "7f643b4000c7b49d3fa78793326114f1177b4847a872af2d6cacbebd7c03d1c7"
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
