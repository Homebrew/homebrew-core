class Sk < Formula
  desc "Fuzzy Finder in rust!"
  homepage "https://github.com/skim-rs/skim"
  url "https://github.com/skim-rs/skim/archive/refs/tags/v6.1.1.tar.gz"
  sha256 "4626d56e875d0b59da75e8e8e32eced4bd72b7684e3f50fc821c376668d90d5a"
  license "MIT"
  head "https://github.com/skim-rs/skim.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "01219ff95f92423e438bf019d8f23d357ba4e70d4fdda0f6fa4bfbd769eaa47e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "465ba72192edea3c5cf6810a3664861e6f5d4ad3f0d82b6c238480809af954b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7e2850a1dc6dff4701aa9e13532b139feecc35cae7b5c84a75e42880b5440cec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e84da605f949a2204a081b6cf22096fef63bc943e3f7b49ee70bc0e1bdad9950"
    sha256 cellar: :any,                 arm64_linux:       "98da15a837aef24d5cbf7dee2c271e1ceb37efeb350a0765c322b93bb124831b"
    sha256 cellar: :any,                 x86_64_linux:      "cc8c92afa53660cb1b724dfd0abe643d1adcc628551c5fc045ac65bea180c097"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"sk", "--shell")
    bash_completion.install "shell/key-bindings.bash"
    fish_completion.install "shell/key-bindings.fish" => "skim.fish"
    zsh_completion.install "shell/key-bindings.zsh"
    man1.install buildpath.glob("man/man1/*.1")
  end

  test do
    assert_match(/.*world/, pipe_output("#{bin}/sk -f wld", "hello\nworld"))
  end
end
