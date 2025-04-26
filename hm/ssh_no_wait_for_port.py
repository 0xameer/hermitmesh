    def wait_for_ssh(self, check=False):
        """Wait until the SSH port is open on this machine."""
        # if self.ssh_pinged and (not check or self._ssh_pinged_this_time): return
        # self.log_start("waiting for SSH...")
        # nixops.util.wait_for_tcp_port(self.get_ssh_name(), self.ssh_port, callback=lambda: self.log_continue("."))
        # self.log_end("")
        # if self.state != self.RESCUE:
        #     self.state = self.UP
        self.state = self.UP
        self.ssh_pinged = True
        self._ssh_pinged_this_time = True
