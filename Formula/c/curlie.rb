class Curlie < Formula
  desc "Power of curl, ease of use of httpie"
  homepage "https://rs.github.io/curlie/"
  url "https://github.com/rs/curlie/archive/refs/tags/v1.9.0.tar.gz"
  sha256 "dcddb62f4dcc4664e0f39fbb35e138dc41cc4235f80bac0868b6dea82cea675f"
  license "MIT"

  bottle do
    manifest_sha256 "a71a670e771f2235ea7670f8fc54816fbb0ebc8852fa06d48a7440192baf3f8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "313e012a2435001e96d7093f18ef2058c5699188b73779ee34627bebe9f777a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "313e012a2435001e96d7093f18ef2058c5699188b73779ee34627bebe9f777a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "313e012a2435001e96d7093f18ef2058c5699188b73779ee34627bebe9f777a4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b849f4a1f34791959f52022bf9b6e00ba743b21772a91a3dd375cee5804e88ba"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f0a6e9ebeed5ee7554affa08590b4eadc4173fc38a496cb19f6dbe6fb33ba993"
  end

  depends_on "go" => :build

  uses_from_macos "curl"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match "httpbin.org",
      shell_output("#{bin}/curlie -X GET httpbin.org/headers 2>&1")
  end
end
