class Gcsfuse < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.2.1.tar.gz"
  sha256 "8ff59b01a55f5bf9989fb18f17cd90708bab88f6ee184a29ae148bf96a1932fb"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "3a77f66288043173ed8c6dbde30c102dadd161e709c58c7a8754e73781b207d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "5a8d21549fb6cc4a7d70690616676d96fff25875c9d76d4fe7190e110b80e2b2"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "8bc7dede66d06c324d4cb883769e54ba768d6914f99771e5f18ebcbab55a7254"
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
