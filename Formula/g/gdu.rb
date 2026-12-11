class Gdu < Formula
  desc "Disk usage analyzer with console interface written in Go"
  homepage "https://github.com/dundee/gdu"
  url "https://github.com/dundee/gdu/archive/refs/tags/v6.0.0.tar.gz"
  sha256 "ab421e606b95e22b92ad281259cc36a106c6daf315210543a0ac16e720c6f448"
  license "MIT"
  head "https://github.com/dundee/gdu.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(:?\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1d97940d0d6de995b8e9381cae36f66af97a51f5dea5b64efac7f1adcfc25c96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "711d3d81dc64fc40d9808e41ae796ed3931ed5d5ea35d183be08aa6af5901ff5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97857314d2a370ecada659d9e883edb4a1734124eb9794f9f1d0d3b443746579"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0fcb4a46ae700dc7642a631fd2e529409c5df44a17fd94a32df08eeae08a2605"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "07ab6d0cf7d7f86b4541cfa7eacebe023521c55938485e36fcc63a948a2adb1f"
    sha256 cellar: :any,                 x86_64_linux:      "e6e68d002023714829eb8b76ed709041d8148135f74e8e2a78f5b4cbc7ef07d4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    user = Utils.safe_popen_read("id", "-u", "-n")
    major = version.major

    ldflags = %W[
      -X "github.com/dundee/gdu/v#{major}/build.Version=v#{version}"
      -X "github.com/dundee/gdu/v#{major}/build.Time=#{time}"
      -X "github.com/dundee/gdu/v#{major}/build.User=#{user}"
    ]

    system "go", "build", *std_go_args(ldflags:, output: bin/"gdu-go"), "./cmd/gdu"
    man1.install "gdu.1" => "gdu-go.1"
  end

  def caveats
    <<~EOS
      To avoid a conflict with `coreutils`, `gdu` has been installed as `gdu-go`.
    EOS
  end

  test do
    mkdir_p testpath/"test_dir"
    (testpath/"test_dir/file1").write "hello"
    (testpath/"test_dir/file2").write "brew"

    assert_match version.to_s, shell_output("#{bin}/gdu-go -v")
    assert_match "colorized", shell_output("#{bin}/gdu-go --help 2>&1")
    output = shell_output("#{bin}/gdu-go --non-interactive --no-progress #{testpath}/test_dir 2>&1")
    assert_match "4.0 KiB file1", output
  end
end
