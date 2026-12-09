class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.3.tar.gz"
  sha256 "bacd8bb10beacb3a2eb207b2323379d47ffcdf26a3fd60d9ee9e7966f06bbd94"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "d1d04616fd3092443ac8632599df21269ef9edb857ea4eaae41e0738a0f55eb0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bd9459563cba220b66a88ad93a8fdbaa4a11edb77bc097a5a09593baa4a87c1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bd9459563cba220b66a88ad93a8fdbaa4a11edb77bc097a5a09593baa4a87c1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bd9459563cba220b66a88ad93a8fdbaa4a11edb77bc097a5a09593baa4a87c1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "74ff8e060b8134263f9287f0417687ea2359f38313ae5dd95d344bac91fb698b"
    sha256 cellar: :any,                 x86_64_linux:      "f982b0af0ea04004c648c8bd49189b85f22cb341c7e11d0d45f6149fb741fe25"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Avoid building web UI
    ui_path = "internal/server/dist"
    mkdir_p ui_path
    (buildpath/"#{ui_path}/index.html").write "<!DOCTYPE html><html><body><h1>UI not built</h1></body></html>"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/skillshare"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skillshare version")

    assert_match "config not found", shell_output("#{bin}/skillshare sync 2>&1", 1)
  end
end
