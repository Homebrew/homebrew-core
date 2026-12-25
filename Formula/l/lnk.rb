class Lnk < Formula
  desc "Git-native dotfiles management that doesn't suck"
  homepage "https://github.com/yarlson/lnk"
  url "https://github.com/yarlson/lnk/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "cece6c445c68e82b40bb57acb3f7323e0ee6e992394ba0b20026e89c4dd1920a"
  license "MIT"

  bottle do
    manifest_sha256 "eac1edcff1111161dd81be2661d299ce0323cd482bf96ff986b592e346b962cf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95c47bd9a1deee0b887b7c59d8b7b77b4f63787d57a8cb36f5d4c61d04a446e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f6134fec36469699ab98492d4e906763b8c5bdd04de45a3aafaab9e95240f10a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f6134fec36469699ab98492d4e906763b8c5bdd04de45a3aafaab9e95240f10a"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "f6134fec36469699ab98492d4e906763b8c5bdd04de45a3aafaab9e95240f10a"
    sha256 cellar: :any_skip_relocation, sonoma:            "7c56661811939a7085152b699c93933d441613894e633f97b8db8f2a786458c8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "76fb5ae306ac2a5eb4cdaa236124e0a98a0d1a28daa7549a33fbb273085c23b7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3ad77754376bce86e224807383beecd027c467f410e278db17e5383ff385a91a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"lnk", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lnk --version")
    assert_match "lnk repository not initialized", shell_output("#{bin}/lnk list 2>&1", 1)

    (testpath/".vimrc").write "set number\n"
    system bin/"lnk", "init"
    system bin/"lnk", "add", testpath/".vimrc"
    assert_predicate testpath/".vimrc", :symlink?
    assert_equal "set number\n", (testpath/".config/lnk/.vimrc").read
    assert_match ".vimrc", shell_output("#{bin}/lnk list")
  end
end
