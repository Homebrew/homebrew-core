class JsonnetBundler < Formula
  desc "Package manager for Jsonnet"
  homepage "https://github.com/jsonnet-bundler/jsonnet-bundler"
  url "https://github.com/jsonnet-bundler/jsonnet-bundler.git",
      tag:      "v0.6.1",
      revision: "d8b643ddd4fa0a023dd62af2ee28d671742f140c"
  license "Apache-2.0"
  head "https://github.com/jsonnet-bundler/jsonnet-bundler.git", branch: "master"

  bottle do
    manifest_sha256 "520dd6d94627f6671dc8f7f3a8960ffe005ea2ff086402aae133743e1cd8164b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc6dafba26bf98ab69e912c19db7a5a038007ee7f64839b0e82807b026a482e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc6dafba26bf98ab69e912c19db7a5a038007ee7f64839b0e82807b026a482e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dc6dafba26bf98ab69e912c19db7a5a038007ee7f64839b0e82807b026a482e7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "87992e2311a1b8dd0517ef92cae5935642333f0344d332b20111dd20b86c2ba3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f90f246ba8a874f34bc0e9166da9249873c7293694437a6b6fe4c48868aeb777"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}", output: bin/"jb"), "./cmd/jb"
  end

  test do
    assert_match "A jsonnet package manager", shell_output("#{bin}/jb 2>&1")

    system bin/"jb", "init"
    assert_path_exists testpath/"jsonnetfile.json"

    system bin/"jb", "install", "https://github.com/grafana/grafonnet-lib"
    assert_predicate testpath/"vendor", :directory?
    assert_path_exists testpath/"jsonnetfile.lock.json"
  end
end
