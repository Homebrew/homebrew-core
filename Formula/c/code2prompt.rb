class Code2prompt < Formula
  desc "CLI tool to convert your codebase into a single LLM prompt"
  homepage "https://code2prompt.dev/"
  url "https://static.crates.io/crates/code2prompt/code2prompt-4.4.0.crate"
  sha256 "b0dbadfe844ad3b9e27958f67d295edb9763a1fe9e5856cd9371ed5df8623076"
  license "MIT"
  head "https://github.com/mufeedvh/code2prompt.git", branch: "main"

  bottle do
    manifest_sha256 "d82e513651fb47cd7962cc9745c4990a6ce4db6f21b9cf0740736f3e7fd15869"
    sha256 cellar: :any, arm64_golden_gate: "1be7f624c3ad410d8fc12b6b6b0de122acfeb9ed98cfc19bc6758d443270c488"
    sha256 cellar: :any, arm64_tahoe:       "c2fbbbac36da4c85a149688a7d1d74fe428c4c04f8c2901ede483d37f1b8b58a"
    sha256 cellar: :any, arm64_sequoia:     "f35b2e05346b5264e1c489091ab6d6e696c59f041c073d7165812b8f7547570a"
    sha256 cellar: :any, arm64_linux:       "8167832880b4671ba5ac54c45c291be71a7388f2b367a3ff97781376df432fd0"
    sha256 cellar: :any, x86_64_linux:      "7064cd651986b784807058b931b0eb6f70b50f064b2358806bf461dff2225c7d"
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
