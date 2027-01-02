class Weavon < Formula
  desc "Document converter compatible with Pandoc"
  homepage "https://github.com/weavon/weavon"
  url "https://github.com/weavon/weavon/archive/refs/tags/v0.3.3.tar.gz"
  sha256 "b2e427eb121cd146214db509d34926a54cb3411af24405555a76ab40d5c30d61"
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
