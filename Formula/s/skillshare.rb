class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.1.tar.gz"
  sha256 "6190f73aa0f81fc8836147ee919e4f46f61d55c7092f352d2d795fe019c83458"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "3b1549ba92c996083db2f4722563c04e29a4337c1c0d4106452cc80eee29a67f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "04dafbd7773f0785371fa10d8cc5416c680a12dd05d2868cc0f76bda692ffe5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04dafbd7773f0785371fa10d8cc5416c680a12dd05d2868cc0f76bda692ffe5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04dafbd7773f0785371fa10d8cc5416c680a12dd05d2868cc0f76bda692ffe5b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d10da363351dc72d18cbec2b00458a686452f2b1ab7f74feac87c48537086c85"
    sha256 cellar: :any,                 x86_64_linux:      "bd1b8866e7dc10668c761e7392bcd7bfce249aefe23551ddf232b41987328d05"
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
