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
    manifest_sha256 "9157531cdf1a1f4864aedc3aa3df6da7e144f04ef996f4d3a6c0314871dcac0e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28021e4207470a02892ce4de037a799715cc7ea7ece111c14f35e0cb646c7239"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "386eb3cf79cd5f4a8c5f8b28332c2b1e1b0dac66eca6012c3a8a0ad0002989c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c87506dfe0bf4e47de93f7f3a01d2743017c18d3de6f93d0d47ba3098b201610"
    sha256 cellar: :any,                 arm64_linux:       "a78390e48c7729293e85704b2404a996c54a409b730c79d740a9afe19cea2034"
    sha256 cellar: :any,                 x86_64_linux:      "5dec9658cbcc3b15ef6e3eadb5801e0524d938da91c9449714423beabaea642a"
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
