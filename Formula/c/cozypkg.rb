class Cozypkg < Formula
  desc "CLI for managing Cozystack packages"
  homepage "https://cozystack.io"
  url "https://github.com/cozystack/cozystack/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "9af8488e176487bebf68377700a660b89f7e04e326523c3fec73e2ad48685424"
  license "Apache-2.0"
  head "https://github.com/cozystack/cozystack.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1193274fa09d5d36530b69509513ccfcc4e67fbc381af3fc8527a5091c2321ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "386a4e5d7fe05f7581823b8fbae97a6034eea231b88ac5b87a982be6ec94cd93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "db332fd35b5509519785331fe610157491757af6b8ea2ddc59a2ad9a94142b41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb8fdf0e4ca0c800dae47aaf94ed79c52355e74c0a5f8af301e7920aa8c4e922"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "93e9adc85cc88c1e8965d27ebca70732ad81e6523ddae675c05ea24b13232b5a"
    sha256 cellar: :any,                 x86_64_linux:      "4970f70d6394bbc2dcd65135d45d224ef77988ef226782e4df8af8baf5a9a490"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/cozystack/cozystack/cmd/cozypkg/cmd.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/cozypkg"
    generate_completions_from_executable(bin/"cozypkg", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cozypkg --version")

    ENV["KUBECONFIG"] = testpath/"nonexistent-kubeconfig"
    output = shell_output("#{bin}/cozypkg list 2>&1", 1)
    assert_match "failed to get kubeconfig", output
    assert_match "try setting KUBERNETES_MASTER environment variable", output
  end
end
