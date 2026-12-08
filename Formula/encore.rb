class Encore < Formula
    desc "The static analysis-powered Go framework for building backend applications"
    homepage "https://encore.dev"
    license "Mozilla Public License, version 2.0"
    head "https://github.com/encoredev/encore.git", branch: "v1"

    release_version = "1.58.12"
    checksums = {
        "darwin_arm64" => "9e5d04fb176e52aa4e33500d1225a5f1c3eb38ba0932c8fc8da0c835a62a1887",
        "darwin_amd64" => "c4a1679e19619a481e86c295c6cc9d54d47f2d3de9fcaa62641b734d5f25e6be",
        "linux_arm64"  => "2436fdffda470d89fd8923bf09ceeb613d12b32e3ce68660ce594c5233218a9e",
        "linux_amd64"  => "19cff213130ee811220527fefee2243cb0dc47f4000e19ef486f515d169d8be2",
    }

    arch = "arm64"
    platform = "darwin"
    on_intel do
        arch = "amd64"
    end
    on_linux do
        platform = "linux"
    end

    url "https://d2f391esomvqpi.cloudfront.net/encore-#{release_version}-#{platform}_#{arch}.tar.gz"
    version release_version
    sha256 checksums["#{platform}_#{arch}"]

    def install
        libexec.install Dir["*"]

        helper = libexec/"bin/git-remote-encore"
        bin.install_symlink Dir[libexec/"bin/*"] - [helper.to_s]

        # `git push` to an encore:// remote runs git-remote-encore, which git
        # finds on PATH by that exact name, so only one formula can link it.
        # A v2 formula's pushes the same way, so it is left in place; this
        # formula's own, from the version being upgraded, is replaced.
        linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
        other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
        bin.install_symlink helper unless other_formula


        # Install bash completion
        output = Utils.safe_popen_read(bin/"encore", "completion", "bash")
        (bash_completion/"encore").write output

        # Install zsh completion
        output = Utils.safe_popen_read(bin/"encore", "completion", "zsh")
        (zsh_completion/"_encore").write output

        # Install fish completion
        output = Utils.safe_popen_read(bin/"encore", "completion", "fish")
        (fish_completion/"encore.fish").write output
    end

    test do
        system "#{bin}/encore", "check"
    end
end
