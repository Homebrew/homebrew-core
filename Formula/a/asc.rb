class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.27.0.tar.gz"
  sha256 "980487ea0c936e3f4660a666cb2bf6c844c62ffceee19b190fc735982c7ad37b"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "527f3f121dc83feb4678e120ad767be0415cd876bb04fd26c051cdbbf9f6e190"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de7c5109ab5a51772e2085fa6672695e49f6fc7d6dc265567f94a365c1257de6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d92a9f6b74378f30c7a242519d85481762dca00452d28d38e696d6079674b81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9e56348c5948e33126ed91dbc2426d42eb30da92f6f5eaaa399d9b143375c0ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8d236012f7112b658b37d0ec7b81c5dff8b1fe2a2e039e8e822acf67cd4e11ae"
    sha256 cellar: :any,                 x86_64_linux:      "e8a08a614385a37e3075b004e5c09551742725a847cf99501d9ea65fc5ae5461"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
