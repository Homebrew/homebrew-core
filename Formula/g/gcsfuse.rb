class Gcsfuse < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.2.2.tar.gz"
  sha256 "69ccabb6b4a1c71dccb4a08c13534a3a1830c4d5b8fe11585dc7a23558353a96"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "a693cb73d8eec359195ac1639ca900615a35407ca27636a9ec2e770c40b4e6e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "7f4f19deb91087d4f9edb43339512e0cc85bf6fa86cd481cddbaf20721c6d6f9"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0ffb7f7d8540e741bbe0aa759f88ad02ed34215b553b4c0f8d16378d6c4df6f5"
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
