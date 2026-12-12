class C2patool < Formula
  desc "CLI for working with C2PA manifests and media assets"
  homepage "https://contentauthenticity.org"
  url "https://github.com/contentauth/c2patool/archive/refs/tags/v0.29.1.tar.gz"
  sha256 "8e84ba35f3c51bc76afcdaab136b5c5bddea08fc950cd1d0eb7af8e05e0dfc41"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/contentauth/c2patool.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8727ee96a1e074497ee9580e8205765e217fc873f1ed02ac1d6c91dbca96e3ad"
    sha256 cellar: :any, arm64_golden_gate: "77e32b5a740b0e3d1c96539ed85c566729f72e649496029c8718cfab1a1a42c5"
    sha256 cellar: :any, arm64_tahoe:       "cb1c0a0737386513a0b897939940d04859211d4a9f2da2effeabd0edd55c33de"
    sha256 cellar: :any, arm64_sequoia:     "7f5437196eedaf1fadcf95d3c779efebdf7bfa11095885b05dba39426b09ca0e"
    sha256 cellar: :any, arm64_linux:       "fcb0c7268265f5a7aeb95f1b7a2cb96d31fdf07afff1a175b71f91b44ce469e5"
    sha256 cellar: :any, x86_64_linux:      "36d3faeb0c2d1c543e31340878bd22691001bb5ed5e13b746fba4077fe94ba11"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/c2patool -V").strip

    (testpath/"test.json").write <<~JSON
      {
        "assertions": [
          {
            "label": "com.example.test",
            "data": {
              "my_key": "my_value"
            }
          }
        ]
      }
    JSON

    system bin/"c2patool", test_fixtures("test.png"), "-m", "test.json", "-o", "signed.png", "--force"

    output = shell_output("#{bin}/c2patool signed.png")
    assert_match "\"issuer\": \"C2PA Test Signing Cert\"", output
  end
end
