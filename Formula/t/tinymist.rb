class Tinymist < Formula
  desc "Services for Typst"
  homepage "https://myriad-dreamin.github.io/tinymist/"
  url "https://github.com/Myriad-Dreamin/tinymist/archive/refs/tags/v0.15.14.tar.gz"
  sha256 "e6ed9d6482e73dac7a2c865ca4b1adc8e5e9d5249e23d5fd6fe0ef90bf48f852"
  license "Apache-2.0"
  head "https://github.com/Myriad-Dreamin/tinymist.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3bc3fd7a7fe805e2e26c3d2af5118d93f68379af8d1fca68c2740b5f3f1c3258"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eca2127682217b5ce94d64732af0071439d5bca02e2624d41e6051f8c43ab1fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52f2ef1f4cf943a92f505e5aba1a153d22c4dc653098cb1a77558c5f29f0cd5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "85934238a9aaff4ad57eb031a221b920f53aecefa3d111439b9e38afb00fbf42"
    sha256 cellar: :any,                 arm64_linux:       "8f8cb015ccd55abdbd338015514877813512bcd09598363d91bc55d8c496b4bd"
    sha256 cellar: :any,                 x86_64_linux:      "59f21bc141c909e33424d652af8e77614716bd50ad7f1facb9deda73634077cf"
  end

  depends_on "rust" => :build

  # `tinymist` uses `cargo_metadata` in build script, which fetches `crates.io` data
  allow_network_access! :build

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/tinymist-cli")
    generate_completions_from_executable(bin/"tinymist", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    system bin/"tinymist", "probe"

    (testpath/"test.typ").write("= Hello from tinymist\n")
    system bin/"tinymist", "compile", "test.typ", "test.pdf"

    assert_path_exists testpath/"test.pdf"
    assert_equal "%PDF-", (testpath/"test.pdf").binread(5)
  end
end
