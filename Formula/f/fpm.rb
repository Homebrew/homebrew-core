class Fpm < Formula
  desc "Package manager and build system for Fortran"
  homepage "https://fpm.fortran-lang.org"
  url "https://github.com/fortran-lang/fpm/releases/download/v0.14.0/fpm-0.14.0.zip"
  sha256 "80d4caa2438ab68794685ad18e46605beef0d44beb4c7c3f34de7c14a4fde40e"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "76449a327b5891194dfdd47660306ebabe830e1e220956dfca164fb5cf49a13e"
    sha256 cellar: :any, arm64_golden_gate: "b7a498746d46af0a3b35b629e45bf206c876e86bba476357e4144851cb7210c5"
    sha256 cellar: :any, arm64_tahoe:       "04e1bea52765003980ec4e81a8301c8da0c8b978cfc728f8dea20305aca7cee8"
    sha256 cellar: :any, arm64_sequoia:     "76aeaf59efa4af237cd0beba7f47294f1b65342c5c3399d3e093e88c5a2b67d4"
    sha256 cellar: :any, arm64_linux:       "d634fe8d149579d5025d09e4d0ee1c7bbd7de2dc8ac441d9d08a4e285ae2a796"
    sha256 cellar: :any, x86_64_linux:      "97d878d50a86448ffdd8cdbfe0cc445650e2464b350238f769fdbc2a3e89a9f4"
  end

  depends_on "gcc" # for gfortran

  # Single-file source, used only to bootstrap the full build
  resource "bootstrap" do
    url "https://github.com/fortran-lang/fpm/releases/download/v0.14.0/fpm-0.14.0.F90"
    sha256 "a620bbb6dcb6f704badb63dd0d3b944fd437b3a8e2e4e3acd54ac23ea06bd81b"

    livecheck do
      formula :parent
    end
  end

  # Dependencies pinned in fpm.toml
  resource "toml-f" do
    url "https://github.com/toml-f/toml-f/archive/d7b892b1d074b7cfc5d75c3e0eb36ebc1f7958c1.tar.gz"
    version "d7b892b1d074b7cfc5d75c3e0eb36ebc1f7958c1"
    sha256 "df5ef916117742d69fdd708a36ee5c32283aa4b726a025a816b7d60ce41fd6ed"

    livecheck do
      url "https://raw.githubusercontent.com/fortran-lang/fpm/refs/tags/v#{LATEST_VERSION}/fpm.toml"
      regex(/^toml-f\.rev\s*=\s*"(.+)"$/i)
    end
  end

  resource "M_CLI2" do
    url "https://github.com/urbanjost/M_CLI2/archive/7264878cdb1baff7323cc48596d829ccfe7751b8.tar.gz"
    version "7264878cdb1baff7323cc48596d829ccfe7751b8"
    sha256 "5e5d4674c682a1dc31fe9e8347a91aab02084e9f65891e714f931a87b41fb64c"

    livecheck do
      url "https://raw.githubusercontent.com/fortran-lang/fpm/refs/tags/v#{LATEST_VERSION}/fpm.toml"
      regex(/^M_CLI2\.rev\s*=\s*"(.+)"$/i)
    end
  end

  resource "fortran-regex" do
    url "https://github.com/perazz/fortran-regex/archive/refs/tags/1.1.2.tar.gz"
    sha256 "9e3920201ec81ce3add258e2706b02a841f0cdd1817475ed39f77520d1df3959"

    livecheck do
      url "https://raw.githubusercontent.com/fortran-lang/fpm/refs/tags/v#{LATEST_VERSION}/fpm.toml"
      regex(/^fortran-regex\.tag\s*=\s*"(.+)"$/i)
    end
  end

  resource "jonquil" do
    url "https://github.com/toml-f/jonquil/archive/191b6d8e4007b2d15f428aed26fe9d9a32aca3ca.tar.gz"
    version "191b6d8e4007b2d15f428aed26fe9d9a32aca3ca"
    sha256 "bd183a1e2784f6038312d4775e290b0b725a0638fd42f78ea94fc543b85c949d"

    livecheck do
      url "https://raw.githubusercontent.com/fortran-lang/fpm/refs/tags/v#{LATEST_VERSION}/fpm.toml"
      regex(/^jonquil\.rev\s*=\s*"(.+)"$/i)
    end
  end

  resource "fortran-shlex" do
    url "https://github.com/perazz/fortran-shlex/archive/refs/tags/2.0.1.tar.gz"
    sha256 "660d1ca12ee8213d7c6061732a48d7fc29a13dd408afc334af26090ea842bfad"

    livecheck do
      url "https://raw.githubusercontent.com/fortran-lang/fpm/refs/tags/v#{LATEST_VERSION}/fpm.toml"
      regex(/^fortran-shlex\.tag\s*=\s*"(.+)"$/i)
    end
  end

  deny_network_access!

  def install
    resource("bootstrap").stage do
      system "gfortran", "-o", buildpath/"fpm-bootstrap", "fpm-#{version}.F90"
    end

    # Point fpm.toml at the staged resources so the build does not fetch
    resources.each do |r|
      next if r.name == "bootstrap"

      r.stage(buildpath/"deps"/r.name)
      # Match the resource's own commit or tag, so a stale resource fails
      name = Regexp.escape(r.name)
      pin = Regexp.escape(File.basename(r.url, ".tar.gz"))
      inreplace "fpm.toml", /^#{name}\.git\s*=.*\n#{name}\.(?:rev|tag)\s*=\s*"#{pin}"$/,
                "#{r.name}.path = \"deps/#{r.name}\""
    end

    system buildpath/"fpm-bootstrap", "install", "--features", "openmp", "--flag", "-g -fbacktrace -O3",
                                      "--prefix", prefix
  end

  test do
    assert_match "Parallel:    OpenMP", shell_output("#{bin}/fpm --version")
    system bin/"fpm", "new", "hello"
    assert_path_exists testpath/"hello"
  end
end
