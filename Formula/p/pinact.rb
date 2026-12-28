class Pinact < Formula
  desc "Pins GitHub Actions to full hashes and versions"
  homepage "https://github.com/suzuki-shunsuke/pinact"
  url "https://github.com/suzuki-shunsuke/pinact/archive/refs/tags/v5.0.2.tar.gz"
  sha256 "b01d407677164b59e21b3ff6f8c0bec4bfcfa42df7611c713de64c9ebf1e009d"
  license "MIT"
  head "https://github.com/suzuki-shunsuke/pinact.git", branch: "main"

  # Pre-release version has a suffix `-\d` for example `3.0.0-0`
  # so we restrict the regex to only match stable versions
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "d6fe8cac6b0697ce516fbb9c0c06121daeab08b052cba4c75a991cecdb7f1840"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c84c01a9477aaacd2425d22f304265f1aceb94ec6c4b0896b7f5b14d28883dd5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c84c01a9477aaacd2425d22f304265f1aceb94ec6c4b0896b7f5b14d28883dd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c84c01a9477aaacd2425d22f304265f1aceb94ec6c4b0896b7f5b14d28883dd5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9abe09f492a7d3bba53ed6b992e779deea29879d961f5bd9a7e36d1c36837d03"
    sha256 cellar: :any,                 x86_64_linux:      "9ad6b4a29b3b857049522253dc7cd637ff10f6e5a4203e4c96b5944d34a05b63"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pinact"
    generate_completions_from_executable(bin/"pinact", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pinact --version")

    (testpath/"action.yml").write <<~YAML
      name: CI

      on: push

      jobs:
        build:
          runs-on: ubuntu-latest
          steps:
            - uses: actions/checkout@v3
            - run: npm install && npm test
    YAML

    system bin/"pinact", "run", "action.yml"

    assert_match(%r{.*?actions/checkout@[a-f0-9]{40}}, (testpath/"action.yml").read)
  end
end
