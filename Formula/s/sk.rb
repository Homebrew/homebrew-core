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
    manifest_sha256 "fb47079e400dc267abc0e58661783cdac007b3c10219dd167e3b7fcd883a6761"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aec505429b16806422a6ad8f90def80ef6ac2aec3ba74aeb909f28f4bc735411"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a29c90776fb76e970840654c0e52d17346f524fb5d2de1b1b962f9e573c5407"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3286b99521c7205077bfaccefb283a813f675c06c9c57170f921c6ce6faf49b8"
    sha256 cellar: :any,                 arm64_linux:       "bdc620b2d21fde310b853bf3dce42191d5aa547422064a793a3a56d23165ad9a"
    sha256 cellar: :any,                 x86_64_linux:      "42e95f398fbdfa3c62dbb56151fb57bf7fb766aa3b87e662a23ada2ba53bb298"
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
