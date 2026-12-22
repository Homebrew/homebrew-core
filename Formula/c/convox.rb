class Convox < Formula
  desc "Command-line interface for the Convox PaaS"
  homepage "https://convox.com/"
  url "https://github.com/convox/convox/archive/refs/tags/3.26.2.tar.gz"
  sha256 "37112d671c1fc7a3bc63abbd9cf631b57c0da3f9351f9279d90a9aaefd067201"
  license "Apache-2.0"
  version_scheme 1
  head "https://github.com/convox/convox.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d9e7cdd6f8a812504991b532043cd4af18d6638918ec888329b9502109f7aa0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d981062328396be78559a010b4d69f317c00f3900c3756dbfb16efc19ee8be16"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2fd255830cb4cdef94f092bb4fd625f3eba6bbc28fd529719eb1dd440a604902"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2666f818130e7d375540bf203926873b7460c86b42c2c1ec5a7da9e810a163b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ed0aa00466229d1492cef1bb0d71ea55d7642d3b5c65b767f3124c14b1765c8b"
    sha256 cellar: :any,                 x86_64_linux:      "709e4a6e36fe3f8900218b9cada373bded74e50baab23b8b8f72440ee5040180"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "systemd" # for libudev
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", "-mod=readonly", *std_go_args(ldflags:), "./cmd/convox"
  end

  test do
    assert_equal "Authenticating with localhost... ERROR: invalid login\n",
      shell_output("#{bin}/convox login -t invalid localhost 2>&1", 1)
  end
end
