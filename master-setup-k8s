#!/bin/bash

set -e

echo "===== Updating System ====="
sudo dnf update -y

echo "===== Disable SELinux ====="
sudo setenforce 0 || true
sudo sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config

echo "===== Disable Swap ====="
sudo swapoff -a
sudo sed -i '/swap/d' /etc/fstab

echo "===== Enable Kernel Modules ====="
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

echo "===== Configure sysctl ====="
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables=1
net.bridge.bridge-nf-call-ip6tables=1
net.ipv4.ip_forward=1
EOF

sudo sysctl --system

echo "===== Install containerd ====="
sudo dnf install -y containerd

sudo mkdir -p /etc/containerd

containerd config default | sudo tee /etc/containerd/config.toml >/dev/null

sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

sudo systemctl enable --now containerd

echo "===== Add Kubernetes Repository ====="

cat <<EOF | sudo tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.34/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.34/rpm/repodata/repomd.xml.key
EOF

echo "===== Install Kubernetes ====="

sudo dnf install -y kubelet kubeadm kubectl

sudo systemctl enable kubelet

echo "====================================="
echo "Run this manually after reboot/setup:"
echo
echo "sudo kubeadm init --apiserver-advertise-address=<MASTER_PRIVATE_IP> --pod-network-cidr=10.244.0.0/16"
echo
echo "Then configure kubectl:"
echo
echo "mkdir -p \$HOME/.kube"
echo "sudo cp /etc/kubernetes/admin.conf \$HOME/.kube/config"
echo "sudo chown \$(id -u):\$(id -g) \$HOME/.kube/config"
echo
echo "Install Flannel:"
echo "kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml"
echo "====================================="
