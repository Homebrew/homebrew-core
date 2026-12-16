class Syft < Formula
  desc "CLI for generating a Software Bill of Materials from container images"
  homepage "https://github.com/anchore/syft"
  url "https://github.com/anchore/syft/archive/refs/tags/v1.58.0.tar.gz"
  sha256 "6c1029eee0ec6cc1f038b0114ede1d849a379b2127e41fd459577e643f1986b0"
  license "Apache-2.0"
  head "https://github.com/anchore/syft.git", branch: "main"

  bottle do
    manifest_sha256 "89afda862c92de202f19c2cb8ae987d95e7788bd187e52eb8968ef8249a9711d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48db71e29ee153f79ebd78df8ed0347435aed3a7f8deb12714edfd911985a4ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2257d523cf8e7c59bb6cdc372f073d68f5699af72d77b9faf04389fd66da541e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9bf20fa50e7d5329fe713989e9ab54bda00568f04ca8cbd36cfe73ab41f7486e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7eab74c2de614d501724ae6540fbeede55338b5db755d0eb3f222df43c129d60"
    sha256 cellar: :any,                 x86_64_linux:      "146bc943044a6af1673b208787be36479b0ee5c999846f769bcf6e7f9a3b167b"
  end

  depends_on "go" => :build

  resource "homebrew-micronaut.cdx.json", :test do
    url "https://raw.githubusercontent.com/anchore/syft/934644232ab115b2518acdb5d240ae31aaf55989/syft/pkg/cataloger/java/test-fixtures/graalvm-sbom/micronaut.json"
    sha256 "c09171c53d83db5de5f2b9bdfada33d242ebf7ff9808ad2bd1343754406ad44e"
  end

  # `test do` block downloads a test fixture resource
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.gitCommit=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/syft"

    generate_completions_from_executable(bin/"syft", shell_parameter_format: :cobra)
  end

  test do
    testpath.install resource("homebrew-micronaut.cdx.json")
    # Redirect stderr so the progress UI does not engage on the sandbox PTY and hang
    output = shell_output("#{bin}/syft convert #{testpath}/micronaut.json 2>/dev/null")
    assert_match "netty-codec-http2  4.1.73.Final  UnknownPackage", output

    assert_match version.to_s, shell_output("#{bin}/syft --version")
  end
end
