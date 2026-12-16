class Skm < Formula
  desc "Simple and powerful SSH keys manager"
  homepage "https://timothyye.github.io/skm"
  url "https://github.com/TimothyYe/skm/archive/refs/tags/v0.9.4.tar.gz"
  sha256 "07aab769c796f662b1f578be579085af9cd96ab494f293ecbbb8e0fd8155158a"
  license "MIT"
  head "https://github.com/TimothyYe/skm.git", branch: "master"

  bottle do
    manifest_sha256 "dc3440fdebb0d6ca1fa416b71944d9bbc4ac38775873d75076a8fb33927df028"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad07c51d8c411f23604b6c3249daad9c5d34d2319b8706ae8088155f77993cf6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad07c51d8c411f23604b6c3249daad9c5d34d2319b8706ae8088155f77993cf6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad07c51d8c411f23604b6c3249daad9c5d34d2319b8706ae8088155f77993cf6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1a76ba6ed8bd47d26411e1d155451856488cff63bca5fb12fc3bcb5e499e78ff"
    sha256 cellar: :any,                 x86_64_linux:      "8fc9fc9fdd229b3c020f9b5fcc9f86914163885c4c454bba6e17079607369a58"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/skm"
    bash_completion.install "completions/skm.bash"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skm --version")

    store = testpath/"store"
    ssh = testpath/"ssh"
    ssh.mkpath
    output = shell_output("#{bin}/skm --store-path #{store} --ssh-path #{ssh} init")
    assert_match "SSH key store initialized", output
    assert_predicate store, :directory?
  end
end
