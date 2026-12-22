class Rclone < Formula
  desc "Rsync for cloud storage"
  homepage "https://rclone.org/"
  url "https://github.com/rclone/rclone/archive/refs/tags/v1.76.1.tar.gz"
  sha256 "5fc4291ed3323bf39ea073b030b02afecf0b016d9e465b66d59f03781877cdaf"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rclone/rclone.git", branch: "master"

  bottle do
    manifest_sha256 "4af7038db20801e8248f5d7e002b65c0da883d97d2daa2c42396ecfd0a1b4f0e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "352366ff0186d74b6b7c8b94f2bf831ab37806cf4f7f4bfdd0e06e707e4c35e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "105ae61ff11fefe5f879d2f06dbdf68165b58e698150784062d8e52b0318ee23"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21c6132356e276b12e3a1201d2d68f375b6c03bad2f72afcb1947686a2321478"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b615f3427e103a591bcc56f45a1839dc9393286e9a6b3513de8e5b0d78066b49"
    sha256 cellar: :any,                 x86_64_linux:      "e5c7b44993ffd0ddfeea635ad38b7223e3cf368f65e47d4d3be8d3e0a0e5cb71"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/rclone/rclone/fs.Version=v#{version}]
    tags = "brew" if OS.mac?
    system "go", "build", *std_go_args(ldflags:, tags:)
    man1.install "rclone.1"
    system bin/"rclone", "genautocomplete", "bash", "rclone.bash"
    system bin/"rclone", "genautocomplete", "zsh", "_rclone"
    system bin/"rclone", "genautocomplete", "fish", "rclone.fish"
    bash_completion.install "rclone.bash" => "rclone"
    zsh_completion.install "_rclone"
    fish_completion.install "rclone.fish"
  end

  def caveats
    <<~EOS
      Homebrew's installation does not include the `mount` subcommand on macOS which depends on FUSE, use `nfsmount` instead.
    EOS
  end

  test do
    (testpath/"file1.txt").write "Test!"
    system bin/"rclone", "copy", testpath/"file1.txt", testpath/"dist"
    assert_match File.read(testpath/"file1.txt"), File.read(testpath/"dist/file1.txt")
  end
end
