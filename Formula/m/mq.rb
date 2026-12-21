class Mq < Formula
  desc "Jq-like command-line tool for markdown processing"
  homepage "https://mqlang.org/"
  license "MIT"
  head "https://github.com/harehare/mq.git", branch: "main"

  stable do
    url "https://github.com/harehare/mq/archive/refs/tags/v0.12.0.tar.gz"
    sha256 "35c0fcbc7115fabb9f04fb80eb04fd40027e7a6b16aa49c77e0d94caca65a55f"

    # Update `Cargo.lock` file
    patch do
      url "https://github.com/harehare/mq/commit/0d7114b051c33e6126a685a188f465c3fb9d21c2.patch?full_index=1"
      sha256 "70a51126b53378896716041f09c866204e2bd9dbdbd3e1070e5340a17cf4b866"
      type :backport
      resolves "https://github.com/harehare/mq/pull/3282"
    end
  end

  bottle do
    manifest_sha256 "84c053f1a9f0caa16daf547d69a902aa6c5054b9f86c571d847fabf949a7b51c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da457e38339e72e542be108739e8c0a3c351c14ec828fd53e39196088d276afd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b3b14489c9957569ada9ca1b2fca0419b4f6f0c09b645871d41fe6d0864eabd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e276447679d669d6df7ed67ffe177f6cee7747e5f509797e38b6988000994915"
    sha256 cellar: :any,                 arm64_linux:       "5eea43e5f8ba7e45dd467b851460ef0d9c168e004a684db8690304545c36e3c1"
    sha256 cellar: :any,                 x86_64_linux:      "0310c9f169198a8ab2680cd8fd0b838daa7d20f15b89376fdf8e8d5c66f37d5a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/mq-run")
    system "cargo", "install", *std_cargo_args(path: "crates/mq-lsp")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mq --version")

    (testpath/"test.md").write("# Hello World\n\nThis is a test.")
    output = shell_output("#{bin}/mq '.h' #{testpath}/test.md")
    assert_equal "# Hello World\n", output
  end
end
