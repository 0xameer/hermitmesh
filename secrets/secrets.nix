let
  xameer =
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDJHoKJHHnh17L0vv5h1iH4dgtuUWJMrP98UdyRTf+OSJ1e1tTExb/Rgfz3SLcLdh8EC/0Fv6WDaG59HcoXZZnvEKg1mIgqVuhrtUuBtl/0zno1lLwP8pa51NCtaYb4PIRjHp+OqNrLp/X9w/EgJKx0LHQJlltK8uL8vL4AZl/jzmAXERKXNFFfuk9VlVj4McIXm5tm3AC05xdtgiC4lX8+7vrX+ArdiPqT8/h+UkKyMgCbA1I2NB5DV16ubkC9l8taD7i2SPIXYrXRMyZmaVzcfixHpH9kLGZS40meBiNQ/cJKnAqn9WMn0+tadoRmOlKya4GabvHedpZnn6wcuEmMvRw7Pl4NqhrTTyIbbT29KGOBHuMx9Nki3mPqYFjchVZ6sZBXDo5DNB/aZfb8HWKRJzDWG6Y2Gk8K4eb1uNaN1pG+DLLKhUJTXVvJT/AwdwnrPYhFLLtqUob/iv0yEMPi/9tVCo7bzIu4t3CQSlMUCiga1rQJIaYTGfLbNMdtjR0= jasitis@gmail.com";
  thinkpad =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAagZS5ihLo3NUJXr01dkBMy+c94c5Fi11BuGnrXgA1T xameer@disroot.org";
  # add the system thinkpadTest-VM
  users = [ xameer ];
  systems = [ thinkpad ];

in
{
  "xameer-user-password.age".publicKeys = [ xameer ] ++ systems;

}
