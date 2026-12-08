import {
    addVolunteer,
    removeVolunteer,
    getProjectsByVolunteer
} from '../models/volunteers.js';

const processVolunteerSignup = async (req, res) => {
    const userId = req.session.user.user_id;
    const projectId = parseInt(req.params.projectId, 10);

    if (Number.isNaN(projectId)) {
        req.flash('error', 'Invalid project ID.');
        return res.redirect('/projects');
    }

    try {
        await addVolunteer(userId, projectId);
        req.flash('success', 'You are now signed up as a volunteer for this project.');
    } catch (error) {
        console.error('Error adding volunteer:', error);
        req.flash('error', 'Could not sign up as a volunteer. Please try again.');
    }

    const redirectTo = req.body.redirectTo || `/project/${projectId}`;
    res.redirect(redirectTo);
};

const processVolunteerRemove = async (req, res) => {
    const userId = req.session.user.user_id;
    const projectId = parseInt(req.params.projectId, 10);

    if (Number.isNaN(projectId)) {
        req.flash('error', 'Invalid project ID.');
        return res.redirect('/dashboard');
    }

    try {
        await removeVolunteer(userId, projectId);
        req.flash('success', 'You have been removed as a volunteer from this project.');
    } catch (error) {
        console.error('Error removing volunteer:', error);
        req.flash('error', 'Could not remove volunteer status. Please try again.');
    }

    const redirectTo = req.body.redirectTo || '/dashboard';
    res.redirect(redirectTo);
};

const attachVolunteerProjects = async (userId) => {
    return getProjectsByVolunteer(userId);
};

export {
    processVolunteerSignup,
    processVolunteerRemove,
    attachVolunteerProjects
};