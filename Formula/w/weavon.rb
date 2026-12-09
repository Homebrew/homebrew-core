class Weavon < Formula
  desc "Document converter compatible with Pandoc 3.14"
  homepage "https://github.com/weavon/weavon"
  url "https://github.com/weavon/weavon/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "c6b90c5f7f0954516cb3b52293c8fc09afa56de9898958610837f47253688ef5"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/weavon/weavon.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/weavon-cli")
    generate_completions_from_executable(bin/"weavon", "completions")
  end

  test do
    assert_match "weavon #{version}", shell_output("#{bin}/weavon --version")

    (testpath/"hello.md").write <<~MARKDOWN
      # Hello

      Some *text*.
    MARKDOWN
    system bin/"weavon", "hello.md", "-o", "hello.html"
    assert_equal <<~HTML, (testpath/"hello.html").read
      <h1 id="hello">Hello</h1>
      <p>Some <em>text</em>.</p>
    HTML
  end
end
