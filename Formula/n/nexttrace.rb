class Nexttrace < Formula
  desc "Open source visual route tracking CLI tool"
  homepage "https://www.nxtrace.org/"
  url "https://github.com/nxtrace/NTrace-core/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "64991e2dec33a55b8e88446189b2427180372bf3d5195415db65f1d5ccc8eacb"
  license "GPL-3.0-only"
  head "https://github.com/nxtrace/NTrace-core.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e10c4f7954c766504dcc2fbc9181b6fc80ec70704c38a3cc60b68acfcbbaf154"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9691707f80b09f0e6b759d8befe00a171c82bd17c374625ec8d77359863b941b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03e1dcb11237d0921cd0b79471aa6acf1e280d2647170fbe478aab5996ed0d45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59ce98409643189867b3859f7c42d8a99386651502517bd214090870ebc0fcfc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "41520acbe74e5995599166bb01b4f52fa6c2ce1d2454df77bed7627e27f7d5d6"
    sha256 cellar: :any,                 x86_64_linux:      "5296fd59674c13886322223790d0aa6a8f3ebc17d030002b839582e49d07e2d4"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/nxtrace/NTrace-core/config.Version=#{version}
      -X github.com/nxtrace/NTrace-core/config.CommitID=#{tap.user}
      -X github.com/nxtrace/NTrace-core/config.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  def caveats
    <<~EOS
      nexttrace requires root privileges so you will need to run `sudo nexttrace <ip>`.
      You should be certain that you trust any software you grant root privileges.
    EOS
  end

  test do
    # requires `sudo` for linux
    return_status = OS.mac? ? 0 : 1
    output = shell_output("#{bin}/nexttrace --language en 1.1.1.1 2>&1", return_status)
    assert_match "[NextTrace API]", output

    assert_match version.to_s, shell_output("#{bin}/nexttrace --version")
  end
end
