class Dnote < Formula
  desc "Simple command-line notebook"
  homepage "https://www.getdnote.com"
  url "https://github.com/dnote/dnote/archive/refs/tags/cli-v0.20.0.tar.gz"
  sha256 "7ef2d595e901bc3ccac31ec0ec0c1175fd5a87fc89fba4ead1107e84a0a20c24"
  license "Apache-2.0"
  head "https://github.com/dnote/dnote.git", branch: "master"

  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "103ebaeae68181118f444063113a26acf49ab1af17ef70875a17eab580082990"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "423cce26c5fb6230f690c5ffb9546dc79b369559f6aa7e1bf74cee9650d4d4bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7603bceb14252705998e94e569c5727e6544a4870b04091bdcae019073c1df0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b190d70ab10dc033cb4441801539981233ecc3d3007e53614e2750016b94a0fb"
    sha256 cellar: :any,                 arm64_linux:       "1fcc4ca13931ce470439676807cd7d53d1c42ff955f07fad5e5333a3a53d35e7"
    sha256 cellar: :any,                 x86_64_linux:      "7605042bbed501d9ab08166369dd02cb6b16052e6bcb231083140d0a2e7b55dd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-X main.versionTag=#{version} -X main.apiEndpoint=http://localhost:3001/api"
    system "go", "build", *std_go_args(ldflags:, tags: "fts5"), "./pkg/cli"
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath
    ENV["XDG_DATA_HOME"] = testpath
    ENV["XDG_CACHE_HOME"] = testpath

    assert_match version.to_s, shell_output("#{bin}/dnote version")

    desc = "Check disk usage with df -h"
    system bin/"dnote", "add", "linux", "-c", desc
    assert_match desc, shell_output("#{bin}/dnote view linux")
    assert_match desc, shell_output("#{bin}/dnote find 'disk usage'")
  end
end
