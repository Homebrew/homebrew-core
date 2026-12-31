class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.25.0.tar.gz"
  sha256 "69c4c4d56b784360fca6d66f90b30d5619a1e042b2e31fbc5182c3f955afbb29"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "c991956bba5f7a99da04a986be362068833c68dc03c73d2385f8d02a927329f5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc1543a287a50fe5719f4fd4726da92aa5daae6395afc6cb7461ed0ad5b2386b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f5b0a14c2a4ca6bf10a4eb96f849607a8745bdd58866e016e31f54b9cef499d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b25577dab9cede75d2068def952811592a9d0ed1ba66fafdbf0784cf84cb26c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b36458f3c246357807a7db67f30ec0c9c7e63f54f450b603154020d098adfc1"
    sha256 cellar: :any,                 x86_64_linux:      "f501b898b8b1fd131b3b1c5ae289cfe23fec0ae650e591fbbb1e46d15f0941eb"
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
