class Jotter < Formula
  desc "Jupyter notebook TUI with Vim keys, inline plots and rendered LaTeX"
  homepage "https://samox73.github.io/jotter/"
  url "https://github.com/samox73/jotter/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "05c70bd0cb55bf4bded4c7713e27b25cd7660f6069a86906ac36673780194493"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/samox73/jotter.git", branch: "main"

  bottle do
    manifest_sha256 "4babf7671d068f408eac0cbc00d03f8eb26f9e37cbdebeea4e73237e16ab2ed0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c5b5b9e9cd2e7fc8370b0e2c50b2605e720fa6cc069493bc13b64e0958f9ce5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67acf3b56efbdc796f0ba417667c86076dfc72fcda20cd4a59ef4ea3d40525ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7e7d0ce64730632f21bb522e9d25c24b2e4bf0e13dc4e72f9d72cc8c365f0a0a"
    sha256 cellar: :any,                 arm64_linux:       "671003a313119e9ebdd6bd9303f3c91317a5bf1bfe136853670d7e4d3fb918f5"
    sha256 cellar: :any,                 x86_64_linux:      "af94add15ae80e4b8c69bc652f44a7d4a7d94117e364fde39dfba3a152275060"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    system bin/"jotter", "--generate", "generated"
    man1.install "generated/man/jotter.1"
    bash_completion.install "generated/completions/jotter.bash"
    zsh_completion.install "generated/completions/_jotter"
    fish_completion.install "generated/completions/jotter.fish"
    (pkgshare/"completions").install "generated/completions/jotter.nu"
  end

  def caveats
    <<~EOS
      Running notebook code requires a Jupyter kernel, such as ipykernel,
      installed in your project's environment.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jotter --version")

    (testpath/"invalid.ipynb").write '{"metadata":{},"nbformat":4,"nbformat_minor":5}'
    output = shell_output("#{bin}/jotter #{testpath}/invalid.ipynb 2>&1", 1)
    assert_match "parsing #{testpath}/invalid.ipynb", output
    assert_match "missing field `cells`", output
  end
end
