class Micronaut < Formula
  desc "Modern JVM-based framework for building modular microservices"
  homepage "https://micronaut.io/"
  url "https://github.com/micronaut-projects/micronaut-starter/archive/refs/tags/v5.2.9.tar.gz"
  sha256 "66e3d124c4ded70514285056ce8b27f4321db920e37457f22bd8692cb5526b73"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d95a405d6df0c819d2ca72a31897a553e33a29d4d3c2d46afff3371772527ff1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d21f9e465d6668626c192b3bfb0386a25accf4f268fc5fcbeaf03bf1578a628"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4d21f9e465d6668626c192b3bfb0386a25accf4f268fc5fcbeaf03bf1578a628"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d21f9e465d6668626c192b3bfb0386a25accf4f268fc5fcbeaf03bf1578a628"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7e5819453ec68c8a0ffc706fb2ab3d794e6a139de96be763cd1e46f40712af63"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7e5819453ec68c8a0ffc706fb2ab3d794e6a139de96be763cd1e46f40712af63"
  end

  depends_on "gradle" => :build
  depends_on "openjdk@25"

  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")
    system "gradle", "micronaut-cli:assemble", "--exclude-task", "test", "--no-daemon"

    libexec.install "starter-cli/build/exploded/lib"
    (libexec/"bin").install "starter-cli/build/exploded/bin/mn"

    bash_completion.install "starter-cli/build/exploded/bin/mn_completion" => "mn"
    (bin/"mn").write_env_script libexec/"bin/mn", Language::Java.overridable_java_home_env("25")
  end

  test do
    system bin/"mn", "create-app", "hello-world"
    assert_predicate testpath/"hello-world", :directory?
  end
end
