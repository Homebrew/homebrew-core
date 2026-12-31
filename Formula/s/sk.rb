class Sk < Formula
  desc "Fuzzy Finder in rust!"
  homepage "https://github.com/skim-rs/skim"
  url "https://github.com/skim-rs/skim/archive/refs/tags/v6.0.1.tar.gz"
  sha256 "986430ee1f5fc2302ce9f63e8ed839670693252a697ade95bad162d62be77a5a"
  license "MIT"
  head "https://github.com/skim-rs/skim.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4ada5d17da2989568aceb9322b9a275331eb6c0ae352c5fbd327b1c559857760"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33be2742276023fddf10e232c4eb755b2dcb6167b8fd16a37d07f5e5cab72761"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dcf7c6692de00f237d8ea726e9e8d37f3c50b54b55b52e62fb6ff1f0b6513802"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55092cf36752f22d26ebd3485043dd78a7fa9c5e28d88c3a33d61f88f19f9be9"
    sha256 cellar: :any,                 arm64_linux:       "fa28079d1d314fac1880fa87b6e8ed945dc7fa0c3c8469efaf14d7581076df59"
    sha256 cellar: :any,                 x86_64_linux:      "7ef102e1abc1a92af8e837bbb0e3be2ae8da51ed3ecaf0c2f557c0a26e35f379"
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
