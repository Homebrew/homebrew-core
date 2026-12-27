class Taskline < Formula
  desc "Tasks, boards & notes for the command-line habitat"
  homepage "https://github.com/perryrh0dan/taskline"
  url "https://registry.npmjs.org/@perryrh0dan/taskline/-/taskline-1.6.0.tgz"
  sha256 "b27122b0578c6890342ec3742ef14f89aca4315853282f982c1b6dad6b6faba2"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "0124dfee704389f91af44c5e9b214487a09b26ee33e81a69e6e8a741d63802a3"
    sha256 cellar: :any_skip_relocation, all: "8f69fa2b84dbf39b6e680e834da139733f2276129b1d98a7c3a19b4e880f10c5"
  end

  depends_on "node"

  on_linux do
    depends_on "xsel"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    clipboardy_fallbacks_dir = libexec/"lib/node_modules/@perryrh0dan/#{name}/node_modules/clipboardy/fallbacks"
    rm_r(clipboardy_fallbacks_dir) # remove pre-built binaries

    linux_dir = clipboardy_fallbacks_dir/"linux"
    linux_dir.mkpath
    # Replace the vendored pre-built xsel with one we build ourselves.
    # We add unused symlink on macOS to create an all bottle
    ln_sf (formula_opt_bin("xsel")/"xsel").relative_path_from(linux_dir), linux_dir
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tl --version")

    assert_match "Available Boards:", shell_output("#{bin}/tl boards")
  end
end
