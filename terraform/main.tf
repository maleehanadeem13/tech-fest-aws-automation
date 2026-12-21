data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "deployer" {
  key_name   = "techfest-key-lab15"
  public_key = file(pathexpand(var.public_key_path))
}

resource "aws_instance" "techfest_server" {
  count                  = var.server_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public[count.index % 2].id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = aws_key_pair.deployer.key_name
  tags                   = { Name = "techfest-web-server-${count.index + 1}" }

  # A newer Ubuntu image must not show up as a change in "terraform plan"
  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_lb" "web" {
  name               = "techfest-alb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.web.id]
  subnets            = aws_subnet.public[*].id
}

resource "aws_lb_target_group" "web" {
  name     = "techfest-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  health_check {
    path     = "/"
    interval = 15
  }
}

resource "aws_lb_target_group_attachment" "web" {
  count            = var.server_count
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.techfest_server[count.index].id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}
