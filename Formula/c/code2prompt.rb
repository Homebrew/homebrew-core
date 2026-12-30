class Code2prompt < Formula
  desc "CLI tool to convert your codebase into a single LLM prompt"
  homepage "https://code2prompt.dev/"
  url "https://static.crates.io/crates/code2prompt/code2prompt-5.0.0.crate"
  sha256 "3de17eb5193008155fde1b67c0790d212c75067cf521393a9ff840ab6e5d331b"
  license "MIT"
  head "https://github.com/mufeedvh/code2prompt.git", branch: "main"

  bottle do
    manifest_sha256 "2b506498e894379100a9ba6d59499894f45ed9d99d50be334c445afd669b4834"
    sha256 cellar: :any, arm64_golden_gate: "b2641ea7d48d5f3dbb9226b0f2388d3c5868e977aefc8ad35048fde5dc0574fe"
    sha256 cellar: :any, arm64_tahoe:       "1c50063edaaad6ad03eaf36586672490f04d466842911f78717f84cf60b923d4"
    sha256 cellar: :any, arm64_sequoia:     "2eeb04f48436db4a6df2ed393a673f379d501243045e74f5037c147b391e8205"
    sha256 cellar: :any, arm64_linux:       "f8f52cf8bf2454dfe2818b3567c08c30ce981f31d3a40dfd41da3707355bd0c4"
    sha256 cellar: :any, x86_64_linux:      "807e2e8987fb0e95cb588ccff9e26ce621d5cc64946acb6d56ed44e80a2b3b73"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure the correct `openssl` will be picked up.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    path = build.head? ? "crates/code2prompt" : "."
    system "cargo", "install", *std_cargo_args(path:)
  end

  test do
    require "utils/linkage"

    assert_match version.to_s, shell_output("#{bin}/code2prompt --version")

    (testpath/"test.py").write <<~PYTHON
      def hello_world():
          print("Hello, world!")
    PYTHON

    system bin/"code2prompt", "--no-clipboard", "--output-file", "test.json", "--output-format", "json", "test.py"
    json_output = (testpath/"test.json").read
    assert_match "ChatGPT models, text-embedding-ada-002", JSON.parse(json_output)["model_info"]

    [
      dep("openssl").opt_lib/shared_library("libssl"),
      dep("openssl").opt_lib/shared_library("libcrypto"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"code2prompt", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
